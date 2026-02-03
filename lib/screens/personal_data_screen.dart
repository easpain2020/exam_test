import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:examen_test/services/firestore_service.dart';
import 'package:examen_test/models/user_profile.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io'; // Required for File
import 'package:path_provider/path_provider.dart'; // Required for local path
import 'package:path/path.dart' as p; // Required for path manipulation
import 'package:shared_preferences/shared_preferences.dart'; // Required for local storage of image path
import 'package:examen_test/screens/edit_field_screen.dart';

class PersonalDataScreen extends StatefulWidget {
  final User user;

  const PersonalDataScreen({super.key, required this.user});

  @override
  State<PersonalDataScreen> createState() => _PersonalDataScreenState();
}

class _PersonalDataScreenState extends State<PersonalDataScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  late Stream<UserProfile> _userProfileStream;
  String? _profileImagePath; // State variable for local profile image path

  @override
  void initState() {
    super.initState();
    _userProfileStream = _firestoreService.getUserProfile(widget.user.uid);
    _loadImagePath(); // Load profile image path when the screen initializes
  }

  Future<void> _loadImagePath() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _profileImagePath = prefs.getString('profileImagePath');
    });
  }

  Future<void> _pickAndSaveImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final directory = await getApplicationDocumentsDirectory();
      final String fileName = p.basename(image.path);
      final String localPath = p.join(directory.path, fileName);

      final File newImage = await File(image.path).copy(localPath);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profileImagePath', newImage.path);

      setState(() {
        _profileImagePath = newImage.path;
      });
      ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Foto de perfil actualizada correctamente.')),
          );
    }
  }

  Future<void> _removeImage() async {
    final prefs = await SharedPreferences.getInstance();
    final String? imagePath = prefs.getString('profileImagePath');

    print('Attempting to remove image. Stored path: $imagePath');

    if (imagePath != null) {
      try {
        final File imageFile = File(imagePath);
        if (await imageFile.exists()) {
          print('File exists at path: $imagePath. Deleting...');
          await imageFile.delete(); // Delete the file from local storage
          print('File deleted successfully.');
        } else {
          print('File does not exist at path: $imagePath');
        }
      } catch (e) {
        print('Error deleting local image file: $e');
      }
      await prefs.remove(
        'profileImagePath',
      ); // Remove path from SharedPreferences
      print('Removed profileImagePath from SharedPreferences.');
      setState(() {
        _profileImagePath = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto de perfil eliminada correctamente.'),
        ),
      );
    } else {
      print('No profile image path found in SharedPreferences to remove.');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay foto de perfil para eliminar.'),
        ),
      );
    }
  }

  void _showImageOptionsDialog() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Cambiar imagen'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickAndSaveImage();
                },
              ),
              if (_profileImagePath != null) // Only show "Remove" if an image is set
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text('Eliminar imagen'),
                  onTap: () {
                    Navigator.of(context).pop();
                    _removeImage();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Datos Personales',
          style: TextStyle(fontFamily: 'Inter'),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<UserProfile>(
        stream: _userProfileStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Error al cargar los datos.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('No se encontraron datos de usuario.'));
          }

          final userProfile = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Center(
                  child: GestureDetector(
                    onTap: _showImageOptionsDialog,
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(26),
                      backgroundImage: _profileImagePath != null
                          ? FileImage(File(_profileImagePath!))
                          : null,
                      child: _profileImagePath == null
                          ? Icon(
                              Icons.person,
                              size: 50,
                              color: Theme.of(context).colorScheme.primary,
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                _buildDataField(
                  context,
                  title: 'Correo Electrónico',
                  value: userProfile.email,
                  icon: Icons.email,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditFieldScreen(
                          title: 'Correo Electrónico',
                          initialValue: userProfile.email,
                          keyboardType: TextInputType.emailAddress,
                          onSave: (newValue) async {
                            final updatedProfile = userProfile.copyWith(email: newValue);
                            await _firestoreService.updateUserProfile(widget.user.uid, updatedProfile);
                          },
                        ),
                      ),
                    );
                  },
                ),
                _buildDataField(
                  context,
                  title: 'Alias',
                  value: userProfile.alias,
                  icon: Icons.person_outline,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditFieldScreen(
                          title: 'Alias',
                          initialValue: userProfile.alias,
                          keyboardType: TextInputType.text,
                          onSave: (newValue) async {
                            final updatedProfile = userProfile.copyWith(alias: newValue);
                            await _firestoreService.updateUserProfile(widget.user.uid, updatedProfile);
                          },
                        ),
                      ),
                    );
                  },
                ),
                _buildDataField(
                  context,
                  title: 'Nombre y Apellidos',
                  value: userProfile.name,
                  icon: Icons.badge,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditFieldScreen(
                          title: 'Nombre y Apellidos',
                          initialValue: userProfile.name,
                          keyboardType: TextInputType.text,
                          onSave: (newValue) async {
                            final updatedProfile = userProfile.copyWith(name: newValue);
                            await _firestoreService.updateUserProfile(widget.user.uid, updatedProfile);
                          },
                        ),
                      ),
                    );
                  },
                ),
                _buildDataField(
                  context,
                  title: 'Dirección',
                  value: userProfile.address,
                  icon: Icons.home,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditFieldScreen(
                          title: 'Dirección',
                          initialValue: userProfile.address,
                          keyboardType: TextInputType.streetAddress,
                          onSave: (newValue) async {
                            final updatedProfile = userProfile.copyWith(address: newValue);
                            await _firestoreService.updateUserProfile(widget.user.uid, updatedProfile);
                          },
                        ),
                      ),
                    );
                  },
                ),
                _buildDataField(
                  context,
                  title: 'DNI',
                  value: userProfile.dni,
                  icon: Icons.credit_card,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditFieldScreen(
                          title: 'DNI',
                          initialValue: userProfile.dni,
                          keyboardType: TextInputType.text,
                          onSave: (newValue) async {
                            final updatedProfile = userProfile.copyWith(dni: newValue);
                            await _firestoreService.updateUserProfile(widget.user.uid, updatedProfile);
                          },
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDataField(BuildContext context, {required String title, required String value, required IconData icon, VoidCallback? onTap}) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
          title: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          subtitle: Text(
            value.isNotEmpty ? value : 'No especificado',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          onTap: onTap,
        ),
        const Divider(),
      ],
    );
  }
}

