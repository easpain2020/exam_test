import 'package:flutter/material.dart';
import 'package:examen_test/data/user_data.dart';
// import 'package:image_picker/image_picker.dart'; // Uncomment this line and add image_picker to pubspec.yaml
import 'dart:io'; // For File class, needed if using image_picker

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _usernameController = TextEditingController();
  String? _imagePath; // To store the path of the selected image

  @override
  void initState() {
    super.initState();
    _usernameController.text = userManager.currentUser.username;
    _imagePath = userManager.currentUser.profilePicturePath;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  // Future<void> _pickImage() async {
  //   final picker = ImagePicker();
  //   final pickedFile = await picker.pickImage(source: ImageSource.gallery);

  //   if (pickedFile != null) {
  //     setState(() {
  //       _imagePath = pickedFile.path;
  //     });
  //   }
  // }

  void _saveProfile() {
    userManager.updateUsername(_usernameController.text);
    userManager.updateProfilePicture(_imagePath);
    Navigator.pop(context); // Go back to ProfileScreen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Perfil'),
        backgroundColor: const Color.fromRGBO(58, 137, 122, 1),
        foregroundColor: Colors.white,
        titleSpacing: -10,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton(
              onPressed: () {},
              icon: Image.asset('assets/tu_logo.png'),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(color: Color.fromRGBO(58, 137, 122, 1)),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            // _pickImage(); // Uncomment this line when image_picker is added
                          },
                          child: CircleAvatar(
                            radius: 60,
                            backgroundColor: _imagePath != null
                                ? null // Let the image handle the background
                                : const Color.fromRGBO(
                                    58,
                                    137,
                                    122,
                                    0.3,
                                  ), // Teal shade when no image
                            backgroundImage: _imagePath != null
                                ? FileImage(File(_imagePath!)) as ImageProvider
                                : null,
                            child: _imagePath == null
                                ? const Icon(
                                    Icons.camera_alt,
                                    size: 50,
                                    color: Color.fromRGBO(58, 137, 122, 1),
                                  ) // Icon color also teal
                                : null,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          cursorColor: const Color.fromRGBO(58, 137, 122, 1),
                          controller: _usernameController,
                          decoration: const InputDecoration(
                            labelText: 'Nombre de Usuario',
                            labelStyle: TextStyle(color: Colors.teal),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(15),
                                topRight: Radius.circular(15),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(15),
                                topRight: Radius.circular(15),
                              ),
                              borderSide: BorderSide(color: Colors.teal, width: 2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromRGBO(58, 137, 122, 1),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text('Guardar Cambios'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}