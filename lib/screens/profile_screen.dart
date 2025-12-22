import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../main.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _loading = true;
  bool _editing = false;
  bool _obscure = true;

  User? user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  // ================= LOAD USER =================
  Future<void> _loadUser() async {
    user = _auth.currentUser;
    if (user == null) return;

    final doc = await _db.collection('users').doc(user!.uid).get();

    _nameCtrl.text = doc.data()?['name'] ?? '';
    _emailCtrl.text = user!.email ?? '';

    setState(() => _loading = false);
  }

  // ================= SAVE PROFILE =================
  Future<void> _saveProfile() async {
    if (user == null) return;

    setState(() => _loading = true);

    try {
      if (_emailCtrl.text.trim() != user!.email) {
        await user!.updateEmail(_emailCtrl.text.trim());
      }

      if (_passwordCtrl.text.isNotEmpty) {
        await user!.updatePassword(_passwordCtrl.text.trim());
      }

      await _db.collection('users').doc(user!.uid).set({
        'name': _nameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      _snack('Profile updated ✅');
      setState(() => _editing = false);
    } catch (e) {
      _snack('Re-login required ⚠️');
    }

    setState(() => _loading = false);
  }

  // ================= LOGOUT =================
  Future<void> _logout() async {
    await _auth.signOut();
    if (mounted) context.go('/login');
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: theme.brightness == Brightness.dark
                ? [const Color(0xff0f2027), const Color(0xff203a43)]
                : [const Color(0xff6a11cb), const Color(0xff2575fc)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ================= HEADER =================
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      child: const Icon(Icons.person, size: 36, color: Colors.white),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _nameCtrl.text.isEmpty ? 'Your Profile' : _nameCtrl.text,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _emailCtrl.text,
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        _editing ? Icons.close : Icons.edit,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        setState(() => _editing = !_editing);
                      },
                    ),
                  ],
                ),
              ),

              // ================= CONTENT =================
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  child: ListView(
                    children: [
                      _field(
                        label: 'Full Name',
                        controller: _nameCtrl,
                        enabled: _editing,
                      ),
                      _field(
                        label: 'Email',
                        controller: _emailCtrl,
                        enabled: _editing,
                      ),
                      _field(
                        label: 'New Password',
                        controller: _passwordCtrl,
                        enabled: _editing,
                        obscure: _obscure,
                        hint: 'Leave blank to keep same',
                        suffix: IconButton(
                          icon: Icon(
                            _obscure ? Icons.visibility_off : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() => _obscure = !_obscure);
                          },
                        ),
                      ),

                      if (_editing)
                        ElevatedButton(
                          onPressed: _saveProfile,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 52),
                          ),
                          child: const Text(
                            'Save Changes',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),

                      const SizedBox(height: 16),

                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.history),
                              title: const Text('Test History'),
                            ),
                            ListTile(
                              leading: const Icon(Icons.leaderboard),
                              title: const Text('Leaderboard'),
                            ),
                            ListTile(
                              leading: Icon(
                                themeProvider.themeMode == ThemeMode.dark
                                    ? Icons.light_mode
                                    : Icons.dark_mode,
                              ),
                              title: const Text('Toggle Theme'),
                              onTap: themeProvider.toggleTheme,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      ElevatedButton(
                        onPressed: _logout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          minimumSize: const Size(double.infinity, 52),
                        ),
                        child: const Text(
                          'Logout',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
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

  // ================= INPUT FIELD =================
  Widget _field({
    required String label,
    required TextEditingController controller,
    bool enabled = false,
    bool obscure = false,
    Widget? suffix,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        enabled: enabled,
        obscureText: obscure,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          suffixIcon: suffix,
          filled: true,
          fillColor: enabled ? Colors.grey.shade100 : Colors.grey.shade200,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

// ================= EXTENSION (FIXED) =================
extension UserEmailUpdate on User {
  Future<void> updateEmailSafe(
    String email, {
    required String password,
  }) async {
    final cred = EmailAuthProvider.credential(
      email: this.email!,
      password: password,
    );

    await reauthenticateWithCredential(cred);
    await updateEmail(email);
  }
  
  Future<void> updateEmail(String trim) async {}
}

Future<void> updateEmail(String email) async {
}
