import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final supabase = Supabase.instance.client;

  final titleController = TextEditingController();
  final subjectController = TextEditingController();
  final contentController = TextEditingController();

  // Fetch notes
  Future<List> fetchNotes() async {
    return await supabase
        .from('study_notes')
        .select()
        .order('created_at', ascending: false);
  }

  // Add note
  Future<void> addNote() async {
    if (titleController.text.isEmpty || contentController.text.isEmpty) return;

    await supabase.from('study_notes').insert({
      'title': titleController.text,
      'subject': subjectController.text,
      'content': contentController.text,
      'user_id': supabase.auth.currentUser!.id,
    });

    titleController.clear();
    subjectController.clear();
    contentController.clear();
    setState(() {});
  }

  // Delete note
  Future<void> deleteNote(String id) async {
    await supabase.from('study_notes').delete().eq('id', id);
    setState(() {});
  }

  // Edit note
  Future<void> editNote(String id) async {
    titleController.clear();
    subjectController.clear();
    contentController.clear();

    final note =
        (await supabase.from('study_notes').select().eq('id', id).single())
            as Map;

    titleController.text = note['title'];
    subjectController.text = note['subject'] ?? '';
    contentController.text = note['content'];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Note"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Title"),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: subjectController,
                decoration: const InputDecoration(labelText: "Subject"),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: contentController,
                maxLines: null, // Multi-line content
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(labelText: "Content"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await supabase
                  .from('study_notes')
                  .update({
                    'title': titleController.text,
                    'subject': subjectController.text,
                    'content': contentController.text,
                  })
                  .eq('id', id);

              titleController.clear();
              subjectController.clear();
              contentController.clear();

              setState(() {});
              Navigator.pop(context);
            },
            child: const Text("Update"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("Cancel"),
          ),
        ],
      ),
    );
  }

  // Logout
  Future<void> logout() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.pop(context); // Back to AuthPage
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Study Notes"),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: logout,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Add New Note Form
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: "Title",
                        prefixIcon: Icon(Icons.title),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: subjectController,
                      decoration: const InputDecoration(
                        labelText: "Subject",
                        prefixIcon: Icon(Icons.subject),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: contentController,
                      maxLines: null, // Multi-line content
                      keyboardType: TextInputType.multiline,
                      decoration: const InputDecoration(
                        labelText: "Content",
                        prefixIcon: Icon(Icons.note),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: addNote,
                        child: const Text(
                          "Add Note",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),

            // List of Notes
            Expanded(
              child: FutureBuilder(
                future: fetchNotes(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final notes = snapshot.data as List;

                  if (notes.isEmpty) {
                    return const Center(
                      child: Text(
                        "No notes yet! Add your first note.",
                        style: TextStyle(fontSize: 16),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];

                      return Card(
                        elevation: 4,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          title: Text(note['title']),
                          subtitle: RichText(
                            text: TextSpan(
                              children: [
                                if ((note['subject'] ?? '').isNotEmpty)
                                  TextSpan(
                                    text:
                                        "${note['subject']}\n", // subject bold
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                      fontSize: 14,
                                    ),
                                  ),
                                TextSpan(
                                  text: note['content'], // content normal
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            softWrap: true,
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.indigo,
                                ),
                                tooltip: "Edit Note",
                                onPressed: () => editNote(note['id']),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                tooltip: "Delete Note",
                                onPressed: () => deleteNote(note['id']),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
