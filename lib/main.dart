import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Use your computer's IP (e.g. http://192.168.1.5:3000).
// Android emulator: http://10.0.2.2:3000
const String baseUrl = 'http://YOUR_COMPUTER_IP:3000';

// ---------- API helper ----------
Future<dynamic> api(String path, {String method = 'GET', Map? body}) async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token') ?? '';
  final headers = {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };
  final uri = Uri.parse(baseUrl + path);
  final data = body == null ? null : jsonEncode(body);

  http.Response res;
  switch (method) {
    case 'POST':
      res = await http.post(uri, headers: headers, body: data);
      break;
    case 'PUT':
      res = await http.put(uri, headers: headers, body: data);
      break;
    case 'DELETE':
      res = await http.delete(uri, headers: headers);
      break;
    default:
      res = await http.get(uri, headers: headers);
  }
  return jsonDecode(res.body);
}

void main() => runApp(const NotebookApp());

class NotebookApp extends StatelessWidget {
  const NotebookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notebook',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const AuthScreen(isRegister: false),
    );
  }
}

// ---------- Page 1 & 2: Login / Register ----------
class AuthScreen extends StatefulWidget {
  final bool isRegister;
  const AuthScreen({super.key, required this.isRegister});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool loading = false;

  Future<void> submit() async {
    setState(() => loading = true);
    try {
      final data = await api(
        widget.isRegister ? '/register' : '/login',
        method: 'POST',
        body: {'email': email.text.trim(), 'password': password.text},
      );
      if (data['token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['token']);
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const NotesScreen()),
        );
      } else {
        showMsg(data['error'] ?? 'Something went wrong');
      }
    } catch (e) {
      showMsg('Cannot reach server');
    }
    if (mounted) setState(() => loading = false);
  }

  void showMsg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final reg = widget.isRegister;
    return Scaffold(
      appBar: AppBar(title: Text(reg ? 'Create Account' : 'Login')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: loading ? null : submit,
              child: Text(reg ? 'Register' : 'Login'),
            ),
            TextButton(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => AuthScreen(isRegister: !reg)),
              ),
              child: Text(
                reg ? 'Have an account? Login' : 'New here? Register',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- Page 3: Notes List ----------
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List notes = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final data = await api('/notes');
    if (data is List && mounted) setState(() => notes = data);
  }

  Future<void> openEditor([Map? note]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditorScreen(note: note)),
    );
    load(); // refresh after coming back
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen(isRegister: false)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: logout),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openEditor(),
        child: const Icon(Icons.add),
      ),
      body: notes.isEmpty
          ? const Center(child: Text('No notes yet. Tap + to add one.'))
          : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (_, i) {
                final n = notes[i];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    title: Text(
                      (n['title'] ?? '').toString().isEmpty
                          ? 'Untitled'
                          : n['title'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      n['body'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => openEditor(n),
                  ),
                );
              },
            ),
    );
  }
}

// ---------- Page 4: Note Editor ----------
class EditorScreen extends StatefulWidget {
  final Map? note;
  const EditorScreen({super.key, this.note});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late final title = TextEditingController(text: widget.note?['title'] ?? '');
  late final body = TextEditingController(text: widget.note?['body'] ?? '');

  Future<void> save() async {
    final payload = {'title': title.text, 'body': body.text};
    if (widget.note != null) {
      await api('/notes/${widget.note!['id']}', method: 'PUT', body: payload);
    } else {
      await api('/notes', method: 'POST', body: payload);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> remove() async {
    await api('/notes/${widget.note!['id']}', method: 'DELETE');
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? 'New Note' : 'Edit Note'),
        actions: [
          if (widget.note != null)
            IconButton(icon: const Icon(Icons.delete), onPressed: remove),
          IconButton(icon: const Icon(Icons.check), onPressed: save),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TextField(
                controller: body,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  hintText: 'Write here...',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
