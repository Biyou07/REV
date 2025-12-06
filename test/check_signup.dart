import '../lib//data/databases/db_helper.dart';

void main() async {
  final db = await DBHelper().database;

  final users = await db.query('users');
  print('Users in DB:');
  for (final user in users) {
    print(user);
  }
}