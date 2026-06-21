import 'package:flutter/material.dart';
import 'Signup.dart';
import 'Login.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';
import 'setting.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'add_camera.dart';
class Add_room extends StatefulWidget {
  const Add_room({super.key});

  @override
  State<Add_room> createState() => _Add_room();
}

class _Add_room extends State<Add_room> {
  List data = [];
  bool isLoading = false;
  String privacy="Yes";
  @override
  void initState() {
    super.initState();
    fetchRooms();
  }

  // ---------------- SAFE SETSTATE ----------------
  void safeSetState(VoidCallback fn) {
    if (mounted) setState(fn);
  }
  //------------------add homes--------------------
  Future<void> submitRoom(
  BuildContext context,
  String name,
  String privacy
) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    int? id = prefs.getInt('home_id');

    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Home ID not found")),
      );
      return;
    }

    var url = Uri.parse("http://192.168.18.101:8000/user/addroom");
    bool pri=false;
    if (privacy=="Yes")
    {
      pri=true;
    }
    else
    {
      pri=false;
    }
    var response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "id": id,
        "name": name,
        "privacy":pri,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Room Added Successfully")),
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
  void showAddRoomDialog(BuildContext context) {
  TextEditingController nameController = TextEditingController();
  List<String> items1 = ["Yes", "No"];
  
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Add Room"),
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
                      DropdownButton<String>(
                        value: privacy,
                        isExpanded: true,
                        items: items1.map((item) {
                          return DropdownMenuItem(
                            value: item,
                            child: Text(item),
                          );
                        }).toList(),
                        onChanged: (val) {
                          // setState(() {
                          //   privacy = val!;
                          // });
                          privacy = val!;
                          setState(() {
                            
                          });
                        },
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
              await submitRoom(
                context,
                nameController.text,
                privacy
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
  Future<void> fetchRooms() async {
    safeSetState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      int? id = prefs.getInt('home_id');

      var url = Uri.parse("http://192.168.18.101:8000/user/getrooms");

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
  Widget addRoomButton() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          
          onPressed: () {
             showAddRoomDialog(context);
          },
          style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
          child: const Text("Add Room",style: TextStyle(color: Colors.white),),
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
          "Rooms",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 10),

        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: fetchRooms,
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
  onTap: () async{
    final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('room_id', data[index]["room_id"]);
         Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => Add_camera()),
          );
  },
  child: Card(
    margin: const EdgeInsets.all(10),
    child: Column(
      children: [
        Image.asset(
          "assets/room.jpeg",
          width: double.infinity,
          height: 180,
          fit: BoxFit.cover,
        ),
        ListTile(
          leading: const Icon(Icons.room),
          title: Text(
            data[index]['name'] ?? "No Name",
          ),
          subtitle: Text("Privacy : "+data[index]['privacy'].toString()),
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
        addRoomButton(),
      ],
    ),

    );
  }
}