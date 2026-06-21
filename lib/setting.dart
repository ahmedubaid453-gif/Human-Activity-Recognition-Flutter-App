import 'package:flutter/material.dart';
import 'Login.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPage();
}

class _SettingsPage extends State<SettingsPage> {
  // ---------------- CONTROLLERS ----------------
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController name = TextEditingController();
  TextEditingController DOB = TextEditingController();
  TextEditingController Contact = TextEditingController();

  // ---------------- DROPDOWNS ----------------
  List<String> items1 = ["Male", "Female", "Rather not to say"];
  String Role = "Elder";
  String Gender = "Male";

  // ---------------- IMAGE ----------------
  String img_txt = "Change Picture";
  Uint8List? imageBytes;
  String? base64Image;
  bool imageChanged = false;
  final ImagePicker _picker = ImagePicker();

  // ---------------- LOADING ----------------
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    getUser();
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    DOB.dispose();
    Contact.dispose();
    super.dispose();
  }

  // ---------------- IMAGE PICKERS ----------------
  Future<void> pickFromCamera() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (!mounted) return;

    if (pickedFile != null) {
      imageBytes = await pickedFile.readAsBytes();
      if (!mounted) return;

      setState(() {
        img_txt = "Picture Selected";
        imageChanged = true;
      });
    }
  }

  Future<void> pickFromGallery() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (!mounted) return;

    if (pickedFile != null) {
      imageBytes = await pickedFile.readAsBytes();
      if (!mounted) return;

      setState(() {
        img_txt = "Picture Selected";
        imageChanged = true;
      });
    }
  }

  // ---------------- IMAGE OPTIONS ----------------
  void showOptions() {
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

  // ---------------- BASE64 ----------------
  void convertToBase64() {
    if (imageBytes != null) {
      base64Image = base64Encode(imageBytes!);
    }
  }

  // ---------------- GET USER ----------------
  Future<void> getUser() async {
    if (!mounted) return;
    setState(() {
      isLoading = true;
    });

    var url = Uri.parse("http://192.168.18.101:8000/user/getuser");
    final prefs = await SharedPreferences.getInstance();
    int? id = prefs.getInt('id');
    var body = jsonEncode({"id": id});

    try {
      var response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        var data = jsonDecode(response.body);
        setState(() {
          name.text = data["Name"];
          DOB.text = data["DOB"];
          Contact.text = data["Contact"];
          password.text = data["Password"];
          Role = data["Role"];
          email.text = data["Email"];
          Gender = data["Gender"];

          base64Image = data["Picture"];
          if (base64Image != null && base64Image!.isNotEmpty) {
            try {
              imageBytes = base64Decode(base64Image!);
            } catch (e) {
              imageBytes = null;
            }
          }
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Data Loading Error")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Network Error")),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
    }
  }

  // ---------------- UPDATE USER ----------------
  Future<void> updateUser() async {
    if (!mounted) return;
    setState(() {
      isLoading = true;
    });

    if (imageChanged) {
      convertToBase64();
    }

    var url = Uri.parse("http://192.168.18.101:8000/user/updateuser");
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
      var response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Update Successful")),
        );
      } else {
        var data = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["detail"].toString())),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Network Error")),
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
                        "Personal Details",
                        style: TextStyle(
                          fontSize: 28,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildTextField("Full Name", name),
                      _buildTextField("DOB", DOB),
                      _buildTextField("Contact", Contact),
                      _buildTextField("Password", password),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          const Text(
                            "Email : ",
                            style: TextStyle(fontSize: 16),
                          ),
                          Expanded(child: Text(email.text)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          const Text(
                            "Role : ",
                            style: TextStyle(fontSize: 16),
                          ),
                          Text(Role),
                        ],
                      ),
                      const SizedBox(height: 10),
                      DropdownButton<String>(
                        value: Gender,
                        isExpanded: true,
                        items: items1
                            .map((item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(item),
                                ))
                            .toList(),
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
                      const SizedBox(height: 20),
                      // BUTTONS
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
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
                                        if (email.text.isEmpty ||
                                            password.text.isEmpty ||
                                            Contact.text.isEmpty ||
                                            DOB.text.isEmpty ||
                                            name.text.isEmpty) {
                                          showDialog(
                                            context: context,
                                            builder: (_) => AlertDialog(
                                              title: const Text("Error"),
                                              content:
                                                  const Text("Fill all fields"),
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
                                          await updateUser();
                                        }
                                      },
                                child: isLoading
                                    ? const CircularProgressIndicator(
                                        color: Colors.white,
                                      )
                                    : const Text(
                                        "Save Change",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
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
                                        final prefs =
                                            await SharedPreferences.getInstance();
                                        await prefs.clear();
                                        if (!mounted) return;
                                        Navigator.pushAndRemoveUntil(
                                          context,
                                          MaterialPageRoute(
                                              builder: (_) => LoginScreen()),
                                          (route) => false,
                                        );
                                      },
                                child: const Text(
                                  "Log out",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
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

  // ---------------- TEXT FIELD ----------------
  Widget _buildTextField(String hint, TextEditingController controller,
      {bool isPassword = false}) {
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