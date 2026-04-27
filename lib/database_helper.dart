import 'package:sqlite3/sqlite3.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();

  late Database _db;

  DatabaseHelper._internal();

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'pl04sqlite.db');

    _db = sqlite3.open(path);

    _createTables();
  }

  void _createTables() {
    _db.execute('''
      CREATE TABLE IF NOT EXISTS Cursos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL
      );
    ''');
  }

  void insert(String nome) {
    final stmt = _db.prepare(
      'INSERT INTO Cursos (nome) VALUES (?)',
    );

    stmt.execute([nome]);
    stmt.dispose();
  }

  void delete(int id) {
  final stmt = _db.prepare('DELETE FROM Cursos WHERE id = ?');
  stmt.execute([id]);
  stmt.dispose();
}

  List<Map<String, dynamic>> getAll() {
    final result = _db.select('SELECT * FROM Cursos');

    return result.map((row) {
      return {
        'id': row['id'],
        'nome': row['nome'],
      };
    }).toList();
  }
}