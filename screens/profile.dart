import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_client.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? profile;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  /// Load user profile from Supabase
  Future<void> loadProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final result = await supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    setState(() {
      profile = result;
      loading = false;
    });
  }

  /// Logout user
  Future<void> logout() async {
    await supabase.auth.signOut();
    // AuthGate will handle navigation to login
  }

  /// Edit user name
  Future<void> editName() async {
    final nameController = TextEditingController(text: profile?['name'] ?? '');

    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Name'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, nameController.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      final userId = supabase.auth.currentUser!.id;
      await supabase.from('profiles').update({'name': result}).eq('id', userId);
      await loadProfile(); // refresh UI
    }
  }

  /// Upload avatar from gallery or camera
  Future<void> uploadAvatar() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final picker = ImagePicker();

    // Show bottom sheet to select source
    final source = await showModalBottomSheet<ImageSource?>(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context, ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    // Pick image after modal is closed
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile == null) return;

    // Read file as bytes (works on both mobile and web)
    final Uint8List imageBytes = await pickedFile.readAsBytes();
    final fileExt = pickedFile.name.split('.').last;
    // Add timestamp to make unique filename each time
    final fileName =
        '${user.id}_${DateTime.now().millisecondsSinceEpoch}.$fileExt';

    try {
      // Delete old avatar if exists (optional but recommended)
      if (profile?['avatar_url'] != null) {
        try {
          final oldFileName = profile!['avatar_url'].split('/').last;
          await supabase.storage.from('avatar_url').remove([oldFileName]);
        } catch (e) {
          // Ignore if old file doesn't exist
          print('Could not delete old avatar: $e');
        }
      }

      // Upload to Supabase Storage
      await supabase.storage
          .from('avatar_url')
          .uploadBinary(
            fileName,
            imageBytes,
            fileOptions: FileOptions(
              contentType: 'image/$fileExt',
              upsert: true,
            ),
          );

      // Get public URL
      final publicUrl = supabase.storage
          .from('avatar_url')
          .getPublicUrl(fileName);

      // Update profile
      await supabase
          .from('profiles')
          .update({'avatar_url': publicUrl})
          .eq('id', user.id);

      await loadProfile(); // refresh UI

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture updated!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error uploading image: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    final user = supabase.auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Profile picture with edit button
            Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.deepPurple,
                  backgroundImage: profile?['avatar_url'] != null
                      ? NetworkImage(profile!['avatar_url'])
                      : null,
                  child: profile?['avatar_url'] == null
                      ? const Icon(Icons.person, size: 50)
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: uploadAvatar,
                    child: const CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.deepPurpleAccent,
                      child: Icon(Icons.edit, size: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Name with edit
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  profile?['name'] ?? 'Unknown',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  onPressed: editName,
                ),
              ],
            ),
            const SizedBox(height: 4),

            // Email
            Text(
              user?.email ?? 'No Email',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),

            // Joined Date
            if (profile?['created_at'] != null)
              Text(
                'Joined: ${DateTime.parse(profile!['created_at']).toLocal().toString().split(' ')[0]}',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),

            const Divider(height: 32),

            // Menu
            ListTile(
              leading: const Icon(Icons.shopping_bag),
              title: const Text("Order History"),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text("Wishlist"),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("App Settings"),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Settings coming soon')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: logout,
            ),
          ],
        ),
      ),
    );
  }
}
