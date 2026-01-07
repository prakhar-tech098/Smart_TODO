import '../supabase/supabase_client.dart';

class TaskRepository {
  final _client = SupabaseClientManager.client;

  Future<void> addTask(String title, String category) async {
    await _client.from('tasks').insert({
      'title': title,
      'category': category,
      'is_daily': true,
    });
  }

  Future<List<Map<String, dynamic>>> getTasks() async {
    return await _client.from('tasks').select();
  }
}
