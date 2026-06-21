import 'package:flutter/material.dart';
import 'Signup.dart';
import 'Login.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';
import 'setting.dart';
import 'add_room.dart';
class Elderdashboard extends StatefulWidget {
  const Elderdashboard({super.key});

  @override
  State<Elderdashboard> createState() => _Elderdashboard();
}

class _Elderdashboard extends State<Elderdashboard> {
  int _currentIndex = 0;
  Color c1=Colors.green;
  
  final List<Widget> _pages = [
    DashBoard(),
    Add_home(),
    Add_person(),
    Notifications()
  ];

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
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
  currentIndex: _currentIndex,
  onTap: (index) {
    setState(() {
      _currentIndex = index;
    });
  },
  selectedItemColor: Colors.blue,
  unselectedItemColor: Colors.grey,
  showSelectedLabels: false, // hide selected labels
  showUnselectedLabels: false, // hide unselected labels
  type: BottomNavigationBarType.fixed, // ensures proper layout for >3 items
  items: const [
    BottomNavigationBarItem(
      icon: Icon(Icons.home, size: 30),
      label: "", // no label
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.add_home, size: 30),
      label: "",
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.person_add, size: 30),
      label: "",
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.notifications, size: 30),
      label: "",
    ),
  ],
),
    );
  }
}

// ---------------------- Pages ----------------------

class DashBoard extends StatefulWidget {
  const DashBoard({super.key});

  @override
  State<DashBoard> createState() => _DashBoard();
}

class _DashBoard extends State<DashBoard> {
  Color statusColor = Colors.green;
  String statusText = "Normal";
  int bpm = 68;
  String elderName = "";
  var data = {};

  @override
  void initState() {
    super.initState();
    getName();
  }

  Future<void> getName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      int? id = prefs.getInt('id');

      var url = Uri.parse("http://192.168.18.101:8000/user/getname");
      var response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id": id}),
      );

      if (response.statusCode == 200) {
        data = jsonDecode(response.body);
        if (!mounted) return;
        setState(() {
          elderName = data["Name"];
        });
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Internal Server Error: ${response.statusCode}")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Future<void> updateHealthStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      int? id = prefs.getInt('id');

      var url = Uri.parse("http://192.168.18.101:8000/user/manualnotification");
      var response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id": id}),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.statusCode == 200
                ? "Notification Sent Successfully"
                : "Internal Server Error: ${response.statusCode}",
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Emergency Alert
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
            elevation: 6,
            child: SizedBox(
              width: double.infinity,
              height: 260,
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  const Text("Emergency Alert", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text("Tap to quickly Send Alert to Care Taker", style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 160,
                    height: 160,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(150)),
                      ),
                      onPressed: updateHealthStatus,
                      child: const Text(
                        "Alert",
                        style: TextStyle(fontSize: 38, fontWeight: FontWeight.w600, color: Colors.black),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Health Status
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
            elevation: 6,
            child: SizedBox(
              width: double.infinity,
              height: 140,
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const SizedBox(width: 10),
                      const Text("Health Status", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 5),
                      Text(statusText, style: const TextStyle(fontSize: 14)),
                      const SizedBox(width: 10),
                    ],
                  ),
                  Card(
                    margin: const EdgeInsets.all(10),
                    child: ListTile(
                      leading: Text("BPM : $bpm", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      title: Text(elderName, style: const TextStyle(fontSize: 20)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class Add_person extends StatefulWidget {
  const Add_person({super.key});

  @override
  State<Add_person> createState() => _Add_person();
}

class _Add_person extends State<Add_person> {
  // Priority options
  List<String> items = ["Low", "Medium", "High"];
  String priority = "Low";

  // Text controller for email
  TextEditingController email = TextEditingController();

  // Loading state
  bool isLoading = false;

  // Create request function
  Future<void> createRequest() async {
    setState(() => isLoading = true);

    // Convert priority text to number
    int prior = priority == "High" ? 3 : priority == "Medium" ? 2 : 1;

    try {
      // Get stored user id
      final prefs = await SharedPreferences.getInstance();
      int? id = prefs.getInt('id');

      // API URL
      var url = Uri.parse("http://192.168.18.101:8000/user/createrequest");

      // POST request body
      var body = jsonEncode({
        "elder_id": id,
        "email": email.text.trim(),
        "priority": prior,
        "status": false,
      });

      var response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (!mounted) return;

      // Show feedback to user
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.statusCode == 200 || response.statusCode == 201
                ? "Request Sent Successfully"
                : "Request Failed: ${response.statusCode}",
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  // Helper for label
  Widget _buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    );
  }

  // Helper for text field
  Widget _buildTextField(String hint, TextEditingController controller,
      {bool isPassword = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(
          hintText: hint,
          fillColor: Colors.white,
          filled: true,
          contentPadding: const EdgeInsets.all(16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Colors.black),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 90),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                elevation: 10,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('Add Person',
                          style: TextStyle(fontSize: 28, color: Colors.grey)),
                      const SizedBox(height: 4),
                      const Text('Add CareTaker or Relative',
                          style: TextStyle(fontSize: 18, color: Colors.grey)),
                      const SizedBox(height: 16),
                      _buildLabel('Email'),
                      _buildTextField('Enter Your Email', email),
                      const SizedBox(height: 16),
                      _buildLabel('Priority'),
                      DropdownButton<String>(
                        value: priority,
                        isExpanded: true,
                        items: items
                            .map((item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(item),
                                ))
                            .toList(),
                        onChanged: (val) {
                          setState(() {
                            priority = val!;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3566D6),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15)),
                          ),
                          onPressed: isLoading
                              ? null
                              : () {
                                  if (email.text.isEmpty) {
                                    showDialog(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: const Text("Error"),
                                        content:
                                            const Text("Please Enter Email"),
                                        actions: [
                                          TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context),
                                              child: const Text("OK"))
                                        ],
                                      ),
                                    );
                                  } else {
                                    createRequest();
                                  }
                                },
                          child: isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  "Send Request",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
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
}





































class Add_home extends StatefulWidget {
  const Add_home({super.key});

  @override
  State<Add_home> createState() => _Add_home();
}

class _Add_home extends State<Add_home> {
  List data = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchHomes();
  }

  // ---------------- SAFE SETSTATE ----------------
  void safeSetState(VoidCallback fn) {
    if (mounted) setState(fn);
  }
  //------------------add homes--------------------
  Future<void> submitHome(
  BuildContext context,
  String name,
  String address,
) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    int? id = prefs.getInt('id');

    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User ID not found")),
      );
      return;
    }

    var url = Uri.parse("http://192.168.18.101:8000/user/addhome");

    var response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "id": id,
        "name": name,
        "address": address,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Home Added Successfully")),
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
  void showAddHomeDialog(BuildContext context) {
  TextEditingController nameController = TextEditingController();
  TextEditingController addressController = TextEditingController();

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Add Home"),

        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Name",
              ),
            ),
            TextField(
              controller: addressController,
              decoration: const InputDecoration(
                labelText: "Address",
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
              await submitHome(
                context,
                nameController.text,
                addressController.text,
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
  Future<void> fetchHomes() async {
    safeSetState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      int? id = prefs.getInt('id');

      var url = Uri.parse("http://192.168.18.101:8000/user/gethomes");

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
  Widget addHomeButton() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          
          onPressed: () {
             showAddHomeDialog(context);
          },
          style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
          child: const Text("Add Home",style: TextStyle(color: Colors.white),),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 10),

        const Text(
          "My Home",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 10),

        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: fetchHomes,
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
        await prefs.setInt('home_id', data[index]["home_id"]);
        Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => Add_room()),
          );
    
  },
  child: Card(
    margin: const EdgeInsets.all(10),
    child: Column(
      children: [
        Image.asset(
          "assets/home.jpeg",
          width: double.infinity,
          height: 180,
          fit: BoxFit.cover,
        ),
        ListTile(
          leading: const Icon(Icons.home),
          title: Text(
            data[index]['name'] ?? "No Name",
          ),
          subtitle: Text(
            data[index]['address'] ?? "No Address",
          ),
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
        addHomeButton(),
      ],
    );
  }
}



































class Notifications extends StatefulWidget {
  const Notifications({super.key});

  @override
  State<Notifications> createState() => _Notifications();
}

class _Notifications extends State<Notifications> {
  List data = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    getNotification();
  }

  // ---------------- SAFE SETSTATE ----------------
  void safeSetState(VoidCallback fn) {
    if (mounted) setState(fn);
  }

  // ---------------- GET NOTIFICATIONS ----------------
  Future<void> getNotification() async {
    safeSetState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      int? id = prefs.getInt('id');

      var url = Uri.parse("http://192.168.18.101:8000/user/getnotification");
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
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed: ${response.statusCode}")),
          );
        }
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

  // ---------------- ACCEPT REQUEST ----------------
  Future<void> acceptRequest(int id) async {
    try {
      var url = Uri.parse("http://192.168.18.101:8000/user/acceptrequest");

      var response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id": id}),
      );

      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Accepted Successfully")),
          );
          safeSetState(() {
            int index = data.indexWhere((item) => item['id'] == id);
            if (index != -1) data[index]['status'] = 1;
          });
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Accept Failed: ${response.statusCode}")),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  // ---------------- TIME AGO ----------------
  String timeAgo(String time) {
    final DateTime eventTime = DateTime.parse(time).toUtc();
    final DateTime now = DateTime.now().toUtc();
    final Duration diff = now.difference(eventTime);

    if (diff.inSeconds < 60) {
      return "${diff.inSeconds} sec ago";
    }
    if (diff.inMinutes < 60) {
      return "${diff.inMinutes} min ago";
    }
    if (diff.inHours < 24) {
      return "${diff.inHours} hr ago";
    }
    if (diff.inDays < 7) {
      return diff.inDays == 1 ? "1 day ago" : "${diff.inDays} days ago";
    }

    final local = eventTime.toLocal();
    return "${local.day}/${local.month}/${local.year}";
  }
  Future<void> acceptalert(int id) async {
    try {
      var url = Uri.parse("http://192.168.18.101:8000/user/acceptnotification");

      var response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id": id}),
      );

      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Accepted Successfully")),
          );

          // Remove accepted request from the list
          safeSetState(() {
            data.removeWhere((item) => item['id'] == id);
          });
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Accept Failed: ${response.statusCode}")),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (data.isEmpty) {
      return const Center(
        child: Text(
          "No Notifications Found",
          style: TextStyle(fontSize: 18),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: getNotification,
      child: ListView.builder(
        itemCount: data.length,
        itemBuilder: (context, index) {
          bool showButton =
              data[index]['status'] == 0 || data[index]['status'] == false;

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            elevation: 4,
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(
                  Icons.notifications_active,
                  color: Colors.red,
                ),
              ),
              title: Text(
                data[index]['Name']?.toString() ?? "No Name",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data[index]['Reason']?.toString() ?? "No Reason",
                  ),
                  const SizedBox(height: 4),
                  Text(
                    timeAgo(data[index]['Time'].toString()),
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
              trailing: showButton
                  ? ElevatedButton(
                      onPressed: () {
                        acceptalert(data[index]['id']);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
                      child: const Text(
                        "Accept",
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : const Text("Accepted"),
            ),
          );
        },
      ),
    );
  }
}