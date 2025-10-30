import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kata-Kata Hari Ini',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: KataKataPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class KataKataPage extends StatefulWidget {
  @override
  State<KataKataPage> createState() => _KataKataPageState();
}

class _KataKataPageState extends State<KataKataPage> {
  // List untuk menyimpan data kata-kata
  List<Map<String, dynamic>> listKata = [];

  // Controller untuk input data
  final TextEditingController kataController = TextEditingController();
  final TextEditingController pengarangController = TextEditingController();
  final TextEditingController kategoriController = TextEditingController();
  final TextEditingController searchController = TextEditingController();

  // Menyimpan ID sementara untuk auto-increment
  int nextId = 1;

  // Filter hasil pencarian
  List<Map<String, dynamic>> get filteredList {
    String keyword = searchController.text.toLowerCase();
    if (keyword.isEmpty) return listKata;

    return listKata.where((item) {
      return item['kataKata'].toLowerCase().contains(keyword) ||
          item['pengarang'].toLowerCase().contains(keyword) ||
          item['kategori'].toLowerCase().contains(keyword);
    }).toList();
  }

  void showFormDialog({Map<String, dynamic>? data}) {
    if (data != null) {
      kataController.text = data['kataKata'];
      pengarangController.text = data['pengarang'];
      kategoriController.text = data['kategori'];
    } else {
      clearInput();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(data == null ? 'Tambah Kata-Kata' : 'Edit Kata-Kata'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: kataController,
                decoration: InputDecoration(labelText: 'Kata-kata hari ini'),
              ),
              TextField(
                controller: pengarangController,
                decoration: InputDecoration(labelText: 'Pengarang'),
              ),
              TextField(
                controller: kategoriController,
                decoration: InputDecoration(labelText: 'Kategori'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (data == null) {
                insertData();
              } else {
                updateData(data['id']);
              }
              Navigator.pop(context);
            },
            child: Text(data == null ? 'Simpan' : 'Update'),
          ),
        ],
      ),
    );
  }

  void insertData() {
    setState(() {
      listKata.insert(0, {
        'id': nextId++,
        'kataKata': kataController.text,
        'pengarang': pengarangController.text,
        'kategori': kategoriController.text,
      });
      clearInput();
    });
  }

  void updateData(int id) {
    setState(() {
      int index = listKata.indexWhere((item) => item['id'] == id);
      if (index != -1) {
        listKata[index] = {
          'id': id,
          'kataKata': kataController.text,
          'pengarang': pengarangController.text,
          'kategori': kategoriController.text,
        };
      }
      clearInput();
    });
  }

  void deleteData(int id) {
    setState(() {
      listKata.removeWhere((item) => item['id'] == id);
    });
  }

  void clearInput() {
    kataController.clear();
    pengarangController.clear();
    kategoriController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final dataToShow = filteredList;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kata-Kata Hari Ini'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Cari kata/pengarang/kategori',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                    setState(() {});
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: dataToShow.isEmpty
                  ? const Center(child: Text('Belum ada data.'))
                  : ListView.builder(
                      itemCount: dataToShow.length,
                      itemBuilder: (context, index) {
                        final item = dataToShow[index];
                        return Card(
                          child: ListTile(
                            title: Text(item['kataKata']),
                            subtitle: Text(
                                'Pengarang: ${item['pengarang']} | Kategori: ${item['kategori']}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () =>
                                      showFormDialog(data: item),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => deleteData(item['id']),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => showFormDialog(),
      ),
    );
  }
}
