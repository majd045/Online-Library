import 'package:flutter/material.dart';
import '../main.dart';

class MyBooksScreen extends StatefulWidget {
  const MyBooksScreen({super.key});

  @override
  State<MyBooksScreen> createState() => _MyBooksScreenState();
}

class _MyBooksScreenState extends State<MyBooksScreen> {
  late Future<List<Map<String, dynamic>>> _myBooksFuture;

  @override
  void initState() {
    super.initState();
    _myBooksFuture = _fetchMyBooks();
  }

  Future<List<Map<String, dynamic>>> _fetchMyBooks() async {
    final userId = supabase.auth.currentUser!.id;
    final response = await supabase
        .from('borrowed_books')
        .select('id, borrowed_at, books(title, author, genre)')
        .eq('user_id', userId)
        .order('borrowed_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> _returnBook(String borrowedId, String bookTitle) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Return Book'),
        content: Text('Return "$bookTitle"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Return'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await supabase.from('borrowed_books').delete().eq('id', borrowedId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Book returned successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      setState(() {
        _myBooksFuture = _fetchMyBooks();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _myBooksFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final books = snapshot.data ?? [];
        if (books.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.book_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 12),
                Text(
                  'No borrowed books yet.',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: books.length,
          itemBuilder: (context, index) {
            final item   = books[index];
            final book   = item['books'] as Map<String, dynamic>;
            final borrowedAt = DateTime.parse(item['borrowed_at']).toLocal();
            return Card(
              child: ListTile(
                leading: const Icon(Icons.menu_book, color: Colors.green),
                title: Text(book['title'] ?? ''),
                subtitle: Text(
                  '${book['author']}  •  ${book['genre'] ?? ''}\n'
                  'Borrowed: ${borrowedAt.day}/${borrowedAt.month}/${borrowedAt.year}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(Icons.keyboard_return, color: Colors.red),
                  tooltip: 'Return book',
                  onPressed: () =>
                      _returnBook(item['id'], book['title'] ?? ''),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
