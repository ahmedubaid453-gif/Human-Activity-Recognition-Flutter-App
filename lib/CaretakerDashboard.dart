import 'package:flutter/material.dart';
import 'Signup.dart';
import 'Login.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'setting.dart';
class Caretakerdashboard extends StatefulWidget {
  const Caretakerdashboard({super.key});

  @override
  State<Caretakerdashboard> createState() => _Caretakerdashboard();
}

class _Caretakerdashboard extends State<Caretakerdashboard> {
  int _currentIndex = 0;
  Color c1=Colors.green;
  
  final List<Widget> _pages = [
    DashBoard(),
    Notifications(),
    Add_person(),
    Notifica()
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
      icon: Icon(Icons.notifications, size: 30),
      label: "",
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.person_add, size: 30),
      label: "",
    ),BottomNavigationBarItem(
      icon: Icon(Icons.location_city, size: 30),
      label: "",
    ),
  ],
),
    );
  }
}

// ---------------------- Pages ----------------------//
class DashBoard extends StatefulWidget {
  const DashBoard({super.key});

  @override
  State<DashBoard> createState() => _DashBoard();
}

class _DashBoard extends State<DashBoard> {
  Color statusColor = Colors.red;
  String statusText = "Bad";
  int bpm = 72;

  bool isLoading = true;
  List<Map<String, dynamic>> notifications = [];
  List<Map<String, dynamic>> data = [];
   // ---------------- SAFE SETSTATE ----------------
  void safeSetState(VoidCallback fn) {
    if (mounted) setState(fn);
  }

  @override
  void initState() {
    super.initState();
    getNotification();
    getelders();
  }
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
  // Simulate fetching notifications
  Future<void> getelders() async {
    safeSetState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      int? id = prefs.getInt('id');

      var url = Uri.parse("http://192.168.18.101:8000/user/getelders");
      var response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id": id}),
      );

      if (response.statusCode == 200) {
        List<Map<String, dynamic>> decoded =
    List<Map<String, dynamic>>.from(
      jsonDecode(response.body),
    );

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
  Future<void> getNotification() async {
    safeSetState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      int? id = prefs.getInt('id');

      var url = Uri.parse("http://192.168.18.101:8000/user/getnotificationtop");
      var response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id": id}),
      );

      if (response.statusCode == 200) {
        List<Map<String, dynamic>> decoded =
    List<Map<String, dynamic>>.from(
      jsonDecode(response.body),
    );

safeSetState(() {
  notifications = decoded;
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
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // 🔴 Recent Notification Card
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
            elevation: 6,
            child: SizedBox(
              width: double.infinity,
              height: 360,
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  const Text(
                    "Recent Notification",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : notifications.isEmpty
                            ? const Center(
                                child: Text(
                                  "No Notifications Found",
                                  style: TextStyle(fontSize: 18),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: getNotification,
                                child: ListView.builder(
                                  itemCount: notifications.length,
                                  itemBuilder: (context, index) {
                                    bool showButton =
                                        notifications[index]['status'] == 0 || notifications[index]['status'] == false;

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
                                          notifications[index]['Name']?.toString() ?? "No Name",
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        subtitle: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              notifications[index]['Reason']?.toString() ?? "No Reason",
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              timeAgo(notifications[index]['Time'].toString()),
                                              style:
                                                  const TextStyle(color: Colors.grey, fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 🩺 Health Status Card
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
            elevation: 6,
            child: SizedBox(
              width: double.infinity,
              height: 235,
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  const Text(
                        "Your Elder's",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                  

                  Expanded(
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : data.isEmpty
                            ? const Center(
                                child: Text(
                                  "No Elder Found",
                                  style: TextStyle(fontSize: 18),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: getelders,
                                child: ListView.builder(
                                  itemCount: data.length,
                                  itemBuilder: (context, index) {
                                    return Card(
                                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      elevation: 4,
                                      child: ListTile(
                                        leading: const CircleAvatar(
                                          child: Icon(
                                            Icons.person_3,
                                            color: Colors.blue,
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
                                              data[index]['Email']?.toString() ?? "No email",
                                            ),
                                            const SizedBox(height: 4),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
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
class Add_person extends StatefulWidget {
  const Add_person({super.key});

  @override
  State<Add_person> createState() => _Add_person();
}

class _Add_person extends State<Add_person> {
  List data = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchRequests();
  }

  // ---------------- SAFE SETSTATE ----------------
  void safeSetState(VoidCallback fn) {
    if (mounted) setState(fn);
  }

  // ---------------- GET REQUESTS ----------------
  Future<void> fetchRequests() async {
    safeSetState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      int? id = prefs.getInt('id');

      var url = Uri.parse("http://192.168.18.101:8000/user/checkrequest");

      var response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"caretaker_id": id}),
      );

      if (response.statusCode == 200) {
        List decoded = jsonDecode(response.body);
        safeSetState(() {
          data = decoded;
        });
      } else {
        if (mounted) {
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
      return const Center(child: Text("No Data Found"));
    }

    return RefreshIndicator(
      onRefresh: fetchRequests,
      child: ListView.builder(
        itemCount: data.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              leading: const Icon(Icons.person),
              title: Text(data[index]['name'] ?? "No Name"),
              subtitle: Text("Wants to connect with you"),
              trailing: ElevatedButton(
                onPressed: () {
                  acceptRequest(data[index]['id']);
                },
                child: const Text("Accept"),
              ),
            ),
          );
        },
      ),
    );
  }
}






























class Notifica extends StatefulWidget {
  const Notifica({super.key});

  @override
  State<Notifica> createState() => _Notifica();
}

class _Notifica extends State<Notifica> {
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

      var url = Uri.parse("http://192.168.18.101:8000/user/getLocationNotifications");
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