import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:geolocator/geolocator.dart';
import 'package:auth/models/help_request.dart';
import 'package:auth/services/auth_services.dart';
import 'package:auth/services/help_service.dart';
import 'package:auth/providers/user_provider.dart';
import 'package:auth/screens/profile_screen.dart';
import 'package:auth/services/location_service.dart';
import 'package:auth/screens/help_map_screen.dart';

class HomePageScreen extends StatefulWidget {
  const HomePageScreen({super.key});

  @override
  State<HomePageScreen> createState() => _HomePageScreenState();
}

class _HomePageScreenState extends State<HomePageScreen> {
  final TextEditingController helpController = TextEditingController();
  final HelpService helpService = HelpService();
  final LocationService locationService = LocationService();

  bool _isLoading = false;

  List<HelpRequest> helpRequests = [];

  @override
  void initState() {
    super.initState();
    fetchHelpRequests();
  }

  Future<void> fetchHelpRequests() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = Provider.of<UserProvider>(context, listen: false).user;
      final fetched = await helpService.getHelpRequests(user.token);
      print("📌 API Returned: ${fetched.length} requests"); // Debug
      for (var f in fetched) {
        print("➡️ ${f.description} | status: ${f.status}");
      }
      setState(() {
        helpRequests = fetched;
      });
    } catch (e) {
      print("❌ Fetch error: $e");
      if (!mounted) return; // widget disposed, stop execution
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to fetch requests: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> postHelpRequest() async {
    debugPrint('This is a basic log message.');
    final text = helpController.text.trim();

    setState(() {
      _isLoading = true;
    });

    try {
      final user = Provider.of<UserProvider>(context, listen: false).user;

      if (user.token.isEmpty) {
        throw Exception('User not properly authenticated');
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();
      }

      Position? position;
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        position = await locationService.getCurrentLocation();
      }
      if (!mounted) return; // widget disposed, stop execution

      await helpService.postHelpRequest(
        context: context,
        token: user.token,
        description: text,
        latitude: position?.latitude,
        longitude: position?.longitude,
      );

      if (!mounted) return;
      helpController.clear();

      /// Instead of reloading everything → append new request manually
      setState(() {
        helpRequests.insert(
          0,
          HelpRequest(
            id: DateTime.now().millisecondsSinceEpoch.toString(), // temp ID
            description: text,
            userId: user.id,
            status: 'pending',
            createdAt: DateTime.now(),
            latitude: position?.latitude,
            longitude: position?.longitude,
          ),
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Help request posted successfully!')),
      );
    } catch (e) {
      debugPrint('❌ Error posting help request: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> acceptRequest(int index) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = Provider.of<UserProvider>(context, listen: false).user;
      // Step 1: Get current location
      final position = await locationService.getCurrentLocation();
      if (position == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not get current location')),
        );
        return;
      }
      print('Current Position: ${position.latitude}, ${position.longitude}');
      await helpService.acceptHelpRequest(
        context: context,
        token: user.token,
        requestId: helpRequests[index].id,
        latitude: position.latitude,
        longitude: position.longitude,
      );
      // Step 3: Update local state
      setState(() {
        helpRequests[index] = HelpRequest(
          id: helpRequests[index].id,
          description: helpRequests[index].description,
          userId: helpRequests[index].userId,
          helperId: user.id,
          status: "accepted",
          createdAt: helpRequests[index].createdAt,
          latitude: helpRequests[index].latitude,
          longitude: helpRequests[index].longitude,
          helperLatitude: position.latitude, // update helper location locally
          helperLongitude: position.longitude, // update helper location locally
        );
      });
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => HelpMapScreen(
            helperLat: position.latitude,
            helperLng: position.longitude,
            requests: helpRequests
                .map(
                  (req) => MapHelpRequest(
                    id: req.id,
                    latitude: req.latitude ?? 0.0,
                    longitude: req.longitude ?? 0.0,
                    description: req.description,
                  ),
                )
                .toList(),
          ),
        ),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Accepted: ${helpRequests[index].description}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error accepting request: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> rejectRequest(int index) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final rejectedDescription = helpRequests[index].description;

      // ✅ Remove from the local list only
      setState(() {
        helpRequests.removeAt(index);
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Rejected: $rejectedDescription')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error rejecting request: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> confirmDelete(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this request?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await deleteRequest(index);
    }
  }

  Future<void> deleteRequest(int index) async {
    final String deletedDescription = helpRequests[index].description;

    setState(() {
      _isLoading = true;
    });

    try {
      final user = Provider.of<UserProvider>(context, listen: false).user;
      await helpService.deleteHelpRequest(
        token: user.token,
        requestId: helpRequests[index].id,
      );

      await fetchHelpRequests();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Deleted: $deletedDescription'),
        ), // ✅ Use stored description
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error deleting request: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> editRequest(int index) async {
    final oldDescription = helpRequests[index].description;
    final TextEditingController editController = TextEditingController(
      text: oldDescription,
    );

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Help Request'),
        content: TextField(
          controller: editController,
          decoration: const InputDecoration(
            hintText: 'Enter updated description',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, editController.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        _isLoading = true;
      });

      try {
        final user = Provider.of<UserProvider>(context, listen: false).user;

        await helpService.updateHelpRequest(
          token: user.token,
          requestId: helpRequests[index].id,
          description: result,
        );

        await fetchHelpRequests();

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Help request updated')));
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error updating request: $e')));
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'KindHands',
          style: TextStyle(
            color: Colors.green,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.redAccent),
              child: Text(
                'Hello, ${user.name}',
                style: const TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sign Out'),
              onTap: () => AuthService().signOut(context),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              children: [
                TextField(
                  controller: helpController,
                  decoration: InputDecoration(
                    hintText: 'Need help..?',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _isLoading ? null : postHelpRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'Post',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
                const SizedBox(height: 20),
                const Center(
                  child: Text(
                    'Help Others',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (_isLoading && helpRequests.isEmpty)
                  const Center(child: CircularProgressIndicator()),
                if (!_isLoading && helpRequests.isEmpty)
                  const Center(
                    child: Text(
                      'No help requests available',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ...helpRequests.asMap().entries.map((entry) {
                  final index = entry.key;
                  final request = entry.value;

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                        color: request.status == 'accepted'
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            request.description,
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Posted ${timeago.format(request.createdAt)}',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          if (request.status == 'accepted') ...[
                            const SizedBox(height: 10),
                            Text(
                              'Accepted',
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          if (request.status == 'pending') ...[
                            if (request.userId == user.id)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  ElevatedButton(
                                    onPressed: _isLoading
                                        ? null
                                        : () => editRequest(index),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue,
                                    ),
                                    child: const Text(
                                      'Edit',
                                      style: TextStyle(color: Colors.black),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  ElevatedButton(
                                    onPressed: _isLoading
                                        ? null
                                        : () => confirmDelete(
                                            index,
                                          ), // ✅ updated!
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                    ),
                                    child: const Text(
                                      'Delete',
                                      style: TextStyle(color: Colors.black),
                                    ),
                                  ),
                                ],
                              )
                            else
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  ElevatedButton(
                                    onPressed: _isLoading
                                        ? null
                                        : () => acceptRequest(index),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                    ),
                                    child: const Text(
                                      'Accept',
                                      style: TextStyle(color: Colors.black),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  ElevatedButton(
                                    onPressed: _isLoading
                                        ? null
                                        : () => rejectRequest(index),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.grey,
                                    ),
                                    child: const Text(
                                      'Reject',
                                      style: TextStyle(color: Colors.black),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
