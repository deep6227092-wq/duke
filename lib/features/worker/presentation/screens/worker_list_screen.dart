import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:worker_ai/core/theme/app_theme.dart';
import 'package:worker_ai/core/widgets/glass_card.dart';

class WorkerListScreen extends StatelessWidget {
  const WorkerListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Worker Management'),
        actions: [
          IconButton(icon: const Icon(Icons.filter_list), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: SearchBar(
              hintText: 'Search by name, ID, or phone...',
              leading: const Icon(Icons.search),
              elevation: WidgetStateProperty.all(0),
              backgroundColor: WidgetStateProperty.all(
                Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.05)
              ),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: 5,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: GlassCard(
                    padding: const EdgeInsets.all(12),
                    child: ListTile(
                      onTap: () => context.push('/workers/details/EMP00${index + 1}'),
                      leading: const CircleAvatar(
                        radius: 24,
                        backgroundColor: AppTheme.primaryBlue,
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      title: Text('Worker Name ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('ID: EMP00${index + 1} • Assembly Line'),
                      trailing: const Icon(Icons.chevron_right),
                    ),
                  ),
                );
              },
            ),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/workers/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add Worker'),
      ),
    );
  }
}
