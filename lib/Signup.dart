import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'Login.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreen();
}

class _SignupScreen extends State<SignupScreen> {
  List<String> items = ["Elder", "CareTaker", "Relative"];
  List<String> items1 = ["Male", "Female"];

  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController name = TextEditingController();
  TextEditingController DOB = TextEditingController();
  TextEditingController Contact = TextEditingController();

  String Role = "Elder";
  String Gender = "Male";
  String img_txt = "Upload Picture";

  Uint8List? imageBytes;
  String? base64Image;

  bool isLoading = false;

  final ImagePicker _picker = ImagePicker();

  // ---------------- IMAGE PICKER ----------------
  Future<void> pickFromCamera() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
    );

    if (pickedFile != null) {
      imageBytes = await pickedFile.readAsBytes();
      if (!mounted) return;
      setState(() {
        img_txt = "Picture Selected";
      });
    }
  }

  Future<void> pickFromGallery() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      imageBytes = await pickedFile.readAsBytes();
      if (!mounted) return;
      setState(() {
        img_txt = "Picture Selected";
      });
    }
  }

  void showOptions() {
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SizedBox(
          height: 150,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.camera),
                title: const Text("Camera"),
                onTap: () {
                  Navigator.pop(context);
                  pickFromCamera();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text("Gallery"),
                onTap: () {
                  Navigator.pop(context);
                  pickFromGallery();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------- CONVERT IMAGE ----------------
  void convertToBase64() {
    if (imageBytes != null) {
      base64Image = base64Encode(imageBytes!);
    }
  }

  // ---------------- EMAIL VALIDATION ----------------
  bool isValidEmail(String email) {
    final RegExp emailRegEx = RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    );
    return emailRegEx.hasMatch(email);
  }

  // ---------------- API CALL ----------------
  Future<void> signUpUser() async {
    if (!mounted) return;
    setState(() {
      isLoading = true;
    });

    convertToBase64();

    var url = Uri.parse("http://192.168.18.101:8000/user/signup");

    var body = jsonEncode({
      "email": email.text,
      "password": password.text,
      "dob": DOB.text,
      "phone": Contact.text,
      "name": name.text,
      "gender": Gender,
      "role": Role,
      "personal_pictures": base64Image ?? ""
    });

    try {
      var response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
        },
        body: body,
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("SignUp Successful"),
          ),
        );
      } else {
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Error"),
            content: const Text("SignUp Failed. Check image and email"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              )
            ],
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Network Error"),
        ),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
    }
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 6,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // PROFILE IMAGE
                      Container(
                        height: 90,
                        width: 90,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blueAccent,
                        ),
                        child: imageBytes == null
                            ? const Icon(
                                Icons.person_outline,
                                size: 40,
                                color: Colors.black,
                              )
                            : ClipOval(
                                child: Image.memory(
                                  imageBytes!,
                                  fit: BoxFit.cover,
                                  width: 90,
                                  height: 90,
                                ),
                              ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        "Sign Up",
                        style: TextStyle(
                          fontSize: 28,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildTextField("Full Name", name),
                      _buildTextField("DOB", DOB),
                      _buildTextField("Contact", Contact),
                      _buildTextField("Email", email),
                      _buildTextField(
                        "Password",
                        password,
                        isPassword: true,
                      ),
                      const SizedBox(height: 10),
                      DropdownButton<String>(
                        value: Role,
                        isExpanded: true,
                        items: items.map((item) {
                          return DropdownMenuItem(
                            value: item,
                            child: Text(item),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (!mounted) return;
                          setState(() {
                            Role = val!;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      DropdownButton<String>(
                        value: Gender,
                        isExpanded: true,
                        items: items1.map((item) {
                          return DropdownMenuItem(
                            value: item,
                            child: Text(item),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (!mounted) return;
                          setState(() {
                            Gender = val!;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.upload),
                            onPressed: showOptions,
                          ),
                          Text(img_txt),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3566D6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: isLoading
                              ? null
                              : () async {
                                  // -------- EMAIL FORMAT CHECK --------
                                  if (!isValidEmail(email.text)) {
                                    if (!mounted) return;
                                    showDialog(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: const Text("Error"),
                                        content: const Text(
                                            "Enter a valid email"),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context),
                                            child: const Text("OK"),
                                          )
                                        ],
                                      ),
                                    );
                                    return;
                                  }

                                  if (email.text.isEmpty ||
                                      password.text.isEmpty ||
                                      Contact.text.isEmpty ||
                                      DOB.text.isEmpty ||
                                      name.text.isEmpty ||
                                      imageBytes == null) {
                                    if (!mounted) return;
                                    showDialog(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: const Text("Error"),
                                        content: const Text(
                                            "Fill all fields and upload image"),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context),
                                            child: const Text("OK"),
                                          )
                                        ],
                                      ),
                                    );
                                  } else {
                                    await signUpUser();
                                  }
                                },
                          child: isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  "SignUp",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Already have an account? "),
                          GestureDetector(
                            onTap: () {
                              if (!mounted) return;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LoginScreen(),
                                ),
                              );
                            },
                            child: const Text(
                              "Login",
                              style: TextStyle(color: Colors.blue),
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String hint,
    TextEditingController controller, {
    bool isPassword = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}