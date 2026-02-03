import 'package:examen_test/widgets/bottom_navigation_bar.dart';
import 'package:examen_test/screens/history_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:examen_test/screens/login_screen.dart';
import 'package:examen_test/utils/no_animation_page_route.dart';
import 'package:examen_test/services/firestore_service.dart';
import 'package:examen_test/screens/personal_data_screen.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:examen_test/models/user_profile.dart';
import 'package:examen_test/screens/recent_exams_screen.dart';
import 'package:intl/intl.dart';

import 'examenes_favoritos_screen.dart';
import 'preguntas_favoritas_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user});
  final User user;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedIndex = 3;
  final FirestoreService _firestoreService = FirestoreService();
  String _userName = '';
  String? _profileImagePath;
  late Stream<UserProfile> _userProfileStream;

  @override
  void initState() {
    super.initState();
    _userProfileStream = _firestoreService.getUserProfile(widget.user.uid);
    _loadImagePath();
  }

  Future<void> _loadImagePath() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _profileImagePath = prefs.getString('profileImagePath');
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _showEditNameDialog(BuildContext context) {
    final TextEditingController nameController = TextEditingController(text: _userName);
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Editar Nombre'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(hintText: 'Introduce tu nombre'),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const Text('Guardar'),
              onPressed: () async {
                final newName = nameController.text.trim();
                if (newName.isNotEmpty && newName != _userName) {
                  await _firestoreService.updateUserName(widget.user.uid, newName);
                  setState(() {
                    _userName = newName;
                  });
                }
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        );
      },
    );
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
    }
  }

  Future<void> _removeImage() async {
    final prefs = await SharedPreferences.getInstance();
    final String? imagePath = prefs.getString('profileImagePath');
    if (imagePath != null) {
      try {
        final File imageFile = File(imagePath);
        if (await imageFile.exists()) {
          await imageFile.delete();
        }
      } catch (e) {
        print('Error deleting local image file: $e');
      }
      await prefs.remove('profileImagePath');
      setState(() {
        _profileImagePath = null;
      });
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
              if (_profileImagePath != null)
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
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Image.asset('assets/logo_claro.png', height: 40),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        scrolledUnderElevation: 0.0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  NoAnimationPageRoute(builder: (context) => const LoginScreen()),
                  (Route<dynamic> route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(color: Color(0xFF1B263B)),
        child: SafeArea(
          child: StreamBuilder<UserProfile>(
            stream: _userProfileStream,
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (userSnapshot.hasError) {
                return const Center(child: Text('Ocurrió un error al cargar los datos del usuario.'));
              }
              if (!userSnapshot.hasData) {
                return const Center(child: Text('No se encontraron datos de usuario.'));
              }

              final userProfile = userSnapshot.data!;
              final fetchedUserName = userProfile.name;
              if (_userName != fetchedUserName && mounted) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    setState(() {
                      _userName = fetchedUserName;
                    });
                  }
                });
              }
              String registrationDate = 'Fecha no disponible';
              if (widget.user.metadata.creationTime != null) {
                  registrationDate = DateFormat.yMMMMd('es_ES').format(widget.user.metadata.creationTime!);
              }


              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: _showImageOptionsDialog,
                                child: CircleAvatar(
                                  radius: 35,
                                  backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(26),
                                  backgroundImage: _profileImagePath != null ? FileImage(File(_profileImagePath!)) : null,
                                  child: _profileImagePath == null
                                      ? Icon(Icons.person, size: 40, color: Theme.of(context).colorScheme.primary)
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Bienvenido', style: TextStyle(fontSize: 16, color: Colors.grey, fontFamily: 'Montserrat')),
                                    Text(
                                      _userName.isNotEmpty ? _userName : widget.user.email ?? 'No se pudo cargar el email',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).colorScheme.primary,
                                        fontFamily: 'Montserrat',
                                      ),
                                    ),
                                    if (_userName.isNotEmpty)
                                      IconButton(
                                        icon: const Icon(Icons.edit, size: 20),
                                        onPressed: () => _showEditNameDialog(context),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1, indent: 20, endIndent: 20),
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Text(
                              'Miembro desde: $registrationDate',
                              style: const TextStyle(fontSize: 16, color: Colors.black54, fontFamily: 'Montserrat'),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {},
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                            decoration: const BoxDecoration(color: Color.fromARGB(255, 231, 210, 87)),
                            child: const Row(
                              children: [
                                Icon(Icons.workspace_premium, color: Colors.white, size: 24),
                                SizedBox(width: 15),
                                Text('Hazte Premium', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Montserrat')),
                                Spacer(),
                                Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(
                      color: Colors.white,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              child: Text('CUENTA', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87, fontFamily: 'Montserrat')),
                            ),
                            ListTile(
                              leading: const Icon(Icons.person_outline),
                              title: const Text('Datos Personales', style: TextStyle(fontFamily: 'Montserrat', fontSize: 14)),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => PersonalDataScreen(user: widget.user)),
                                );
                              },
                            ),
                            Divider(height: 1, color: Colors.grey.shade300),
                            ListTile(
                              leading: const Icon(Icons.credit_card),
                              title: const Text('Suscripción', style: TextStyle(fontFamily: 'Montserrat', fontSize: 14)),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                              onTap: () {},
                            ),
                            Divider(height: 1, color: Colors.grey.shade300),
                            const SizedBox(height: 20),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              child: Text('RESULTADOS', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87, fontFamily: 'Montserrat')),
                            ),
                            ListTile(
                              leading: const Icon(Icons.assignment_turned_in_outlined),
                              title: const Text('Exámenes', style: TextStyle(fontFamily: 'Montserrat', fontSize: 14)),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => RecentExamsScreen(user: widget.user),
                                  ),
                                );
                              },
                            ),
                            Divider(height: 1, color: Colors.grey.shade300),
                            
                            const SizedBox(height: 20),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              child: Text('HERRAMIENTAS', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87, fontFamily: 'Montserrat')),
                            ),
                            ListTile(
                              leading: const Icon(Icons.history),
                              title: const Text('Historial', style: TextStyle(fontFamily: 'Montserrat', fontSize: 14)),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => HistoryScreen(user: widget.user)),
                                );
                              },
                            ),
                            Divider(height: 1, color: Colors.grey.shade300),
                            ListTile(
                              leading: const Icon(Icons.favorite),
                              title: const Text('Exámenes Favoritos', style: TextStyle(fontFamily: 'Montserrat', fontSize: 14)),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => FavoriteQuizzesScreen(user: widget.user)),
                                );
                              },
                            ),
                             Divider(height: 1, color: Colors.grey.shade300),
                            ListTile(
                              leading: const Icon(Icons.favorite_border),
                              title: const Text('Preguntas Favoritas', style: TextStyle(fontFamily: 'Montserrat', fontSize: 14)),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                              onTap: () {
                                 Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => FavoriteQuestionsScreen(user: widget.user)),
                                );
                              },
                            ),
                            Divider(height: 1, color: Colors.grey.shade300),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
        user: widget.user,
      ),
    );
  }
}
