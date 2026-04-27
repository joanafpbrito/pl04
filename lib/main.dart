import 'package:flutter/material.dart';
import 'database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await DatabaseHelper.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: MyHomePage());
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final dbHelper = DatabaseHelper.instance;
  final TextEditingController _controller = TextEditingController();

  List<Map<String, dynamic>> _rows = [];

  @override
  void initState() {
    super.initState();
    _query();
  }

void _insert() {
  if (_controller.text.isEmpty) return;

  dbHelper.insert(_controller.text);
  _controller.clear();

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Curso inserido com sucesso!'),
      duration: Duration(seconds: 2),
    ),
  );
}

  void _delete(int id) async {
  final confirm = await showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Confirmar'),
      content: const Text('Deseja apagar este curso?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Apagar'),
        ),
      ],
    ),
  );

  if (confirm == true) {
    dbHelper.delete(id);
    _query();
  }
}

  void _query() {
    final allRows = dbHelper.getAll();

    setState(() {
      _rows = allRows;
    });
  }

  Widget _buildListView() {
    return ListView.builder(
      itemCount: _rows.length,
      itemBuilder: (context, index) {
        final item = _rows[index];

        return ListTile(
          title: Text(item['nome']),
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () {
              _delete(item['id']);
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("SQLite")),
      body: Column(
        children: <Widget>[
          const SizedBox(height: 50),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'Digite o nome do curso',
              ),
            ),
          ),
          ElevatedButton(onPressed: _insert, child: const Text('Inserir')),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: _query, child: const Text('Consultar')),
          Expanded(child: _buildListView()),
        ],
      ),
    );
  }
}
