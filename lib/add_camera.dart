import 'package:flutter/material.dart';
import 'Signup.dart';
import 'Login.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';
import 'setting.dart';
class Add_camera extends StatefulWidget {
  const Add_camera({super.key});

  @override
  State<Add_camera> createState() => _Add_camera();
}

class _Add_camera extends State<Add_camera> {
  List data = [];
  bool isLoading = false;
  @override
  void initState() {
    super.initState();
    fetchCameras();
  }

  // ---------------- SAFE SETSTATE ----------------
  void safeSetState(VoidCallback fn) {
    if (mounted) setState(fn);
  }
  //------------------add homes--------------------
  Future<void> submitCamera(
  BuildContext context,
  String name,String ip_address
) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    int? id = prefs.getInt('room_id');

    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Room ID not found")),
      );
      return;
    }

    var url = Uri.parse("http://192.168.18.101:8000/user/addcameras");
    var response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "id": id,
        "name": name,
        "Ip_address":ip_address,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Camera Added Successfully")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed: ${response.statusCode}")),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Error: $e")),
    );
  }
}
  // ---------------- FETCH HOMES ----------------
  void showAddCameraDialog(BuildContext context) {
  TextEditingController nameController = TextEditingController();
  TextEditingController ipController = TextEditingController();
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Add Camera"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Name",
              ),
            ),
            const SizedBox(height: 10),
                      TextField(
              controller: ipController,
              decoration: const InputDecoration(
                labelText: "Ip_address",
              ),
            ),
          ],
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),

          ElevatedButton(
            onPressed: () async {
              await submitCamera(
                context,
                nameController.text,
                ipController.text
              );
              Navigator.pop(context);
            },
            child: const Text("Add"),
          ),
        ],
      );
    },
  );
}
  Future<void> fetchCameras() async {
    safeSetState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      int? id = prefs.getInt('home_id');

      var url = Uri.parse("http://192.168.18.101:8000/user/getcamera");

      var response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id": id}),
      );

      if (response.statusCode == 200) {
        List decoded = jsonDecode(response.body);

        safeSetState(() {
          data = decoded;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }

    safeSetState(() => isLoading = false);
  }

  // ---------------- ADD HOME BUTTON ----------------
  Widget addCameraButton() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          
          onPressed: () {
             showAddCameraDialog(context);
          },
          style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
          child: const Text("Add Camera",style: TextStyle(color: Colors.white),),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        titleSpacing: 0,
        title: Row(
          children: [
            Image.asset(
              'assets/logo.png',
              height: 40,
            ),
            const SizedBox(width: 8),
            const Text(
              "HAR",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SettingsPage(),
                            ),
                            );
            },
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: Column(
      children: [
        const SizedBox(height: 10),

        const Text(
          "Cameras",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 10),

        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: fetchCameras,
                  child: data.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 200),
                            Center(child: Text("No Data Found")),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: data.length,
                          itemBuilder: (context, index) {
                            return InkWell(
  onTap: () {
    print("Card tapped");
  },
  child: Card(
    margin: const EdgeInsets.all(10),
    child: Column(
      children: [
        Image.asset(
          "assets/camera.jpeg",
          width: double.infinity,
          height: 180,
          fit: BoxFit.cover,
        ),
        ListTile(
          leading: const Icon(Icons.camera_alt_rounded),
          title: Text(
            data[index]['name'] ?? "No Name",
          ),
          subtitle: Text("Ip_Address : "+data[index]['ip_address']),
        ),
      ],
    ),
  ),
);
                          },
                        ),
                ),
        ),

        // 🔥 Bottom Add Home Button
        addCameraButton(),
      ],
    ),

    );
  }
}