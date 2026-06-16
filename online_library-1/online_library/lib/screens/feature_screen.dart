import 'package:flutter/material.dart';
import '../main.dart';

class FeatureScreen extends StatefulWidget {
  const FeatureScreen({super.key});

  @override
  State<FeatureScreen> createState() => _FeatureScreenState();
}

class _FeatureScreenState extends State<FeatureScreen> {
  late Future<List<Map<String, dynamic>>> _booksFuture;
  final _searchController = TextEditingController();
  String _searchQuery = '';
  Set<String> _borrowedBookIds = {};

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadBooks() {
    _booksFuture = _fetchBooks();
    _fetchBorrowedIds();
  }

  Future<List<Map<String, dynamic>>> _fetchBooks() async {
    var query = supabase.from('books').select();
    final response = await query.order('title');
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> _fetchBorrowedIds() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;
    final response = await supabase
        .from('borrowed_books')
        .select('book_id')
        .eq('user_id', userId);
    if (mounted) {
      setState(() {
        _borrowedBookIds = Set<String>.from(
          response.map((r) => r['book_id'] as String),
        );
      });
    }
  }

  Future<void> _borrowBook(String bookId, String bookTitle) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      await supabase.from('borrowed_books').insert({
        'user_id': userId,
        'book_id': bookId,
      });
      if (!mounted) return;
      setState(() => _borrowedBookIds.add(bookId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"$bookTitle" added to My Books!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  List<Map<String, dynamic>> _filterBooks(List<Map<String, dynamic>> books) {
    if (_searchQuery.isEmpty) return books;
    final q = _searchQuery.toLowerCase();
    return books.where((b) {
      return (b['title'] as String).toLowerCase().contains(q) ||
          (b['author'] as String).toLowerCase().contains(q) ||
          ((b['genre'] ?? '') as String).toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [

          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by title, author, or genre...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          const SizedBox(height: 12),


          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _booksFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final all = snapshot.data ?? [];
                final filtered = _filterBooks(all);

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text(
                      'No books found.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    setState(_loadBooks);
                  },
                  child: ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final book = filtered[index];
                      final bookId = book['id'] as String;
                      final isBorrowed = _borrowedBookIds.contains(bookId);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            child: const Icon(Icons.book, color: Colors.blue),
                          ),
                          title: Text(
                            book['title'] ?? '',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${book['author']}  •  ${book['genre'] ?? ''}\n'
                            '${book['description'] ?? ''}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          isThreeLine: true,
                          trailing: isBorrowed
                              ? const Chip(
                                  label: Text(
                                    'Borrowed',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                  backgroundColor: Colors.green,
                                )
                              : ElevatedButton(
                                  onPressed: () =>
                                      _borrowBook(bookId, book['title'] ?? ''),
                                  child: const Text('Borrow'),
                                ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
