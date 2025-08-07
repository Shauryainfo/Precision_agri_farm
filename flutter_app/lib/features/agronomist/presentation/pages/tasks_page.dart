import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});
  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final TextEditingController _taskController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _selectedCategory = 'Field Work';
  String _selectedPriority = 'Medium';
  String _selectedAssignee = 'Self';
  DateTime? _selectedDueDate;
  bool _isLoading = false;
  String _filterStatus = 'All';

  final List<String> _categories = [
    'Field Work',
    'Soil Testing',
    'Crop Monitoring',
    'Pest Control',
    'Irrigation',
    'Harvesting',
    'Equipment Maintenance',
    'Data Analysis',
    'Reporting',
    'Training',
    'Research',
    'Administrative'
  ];

  final List<String> _priorities = ['Low', 'Medium', 'High', 'Urgent'];
  final List<String> _assignees = ['Self', 'Team Member 1', 'Team Member 2', 'External Consultant'];
  final List<String> _statuses = ['All', 'Pending', 'In Progress', 'Completed', 'Overdue'];

  void _addTask() async {
    final task = _taskController.text.trim();
    final description = _descriptionController.text.trim();
    
    if (task.isNotEmpty) {
      setState(() => _isLoading = true);
      try {
        await _firestore.collection('tasks').add({
          'task': task,
          'description': description,
          'category': _selectedCategory,
          'priority': _selectedPriority,
          'assignee': _selectedAssignee,
          'status': 'pending',
          'dueDate': _selectedDueDate?.toIso8601String(),
          'createdAt': FieldValue.serverTimestamp(),
          'completedAt': null,
        });
        
        _taskController.clear();
        _descriptionController.clear();
        _selectedDueDate = null;
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task added successfully!')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add task: $e')),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  void _updateTaskStatus(String taskId, String status) async {
    try {
      await _firestore.collection('tasks').doc(taskId).update({
        'status': status,
        'completedAt': status == 'completed' ? FieldValue.serverTimestamp() : null,
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update task: $e')),
      );
    }
  }

  void _deleteTask(String taskId) async {
    try {
      await _firestore.collection('tasks').doc(taskId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task deleted successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete task: $e')),
      );
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'urgent':
        return Colors.red;
      case 'high':
        return Colors.orange;
      case 'medium':
        return Colors.blue;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'in_progress':
        return Colors.orange;
      case 'pending':
        return Colors.blue;
      case 'overdue':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  bool _isOverdue(String? dueDate) {
    if (dueDate == null) return false;
    final due = DateTime.parse(dueDate);
    return DateTime.now().isAfter(due) && due.isAfter(DateTime.now().subtract(const Duration(days: 365)));
  }

  void _showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Task'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _taskController,
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(value: category, child: Text(category));
                }).toList(),
                onChanged: (value) => setState(() => _selectedCategory = value!),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedPriority,
                      decoration: const InputDecoration(
                        labelText: 'Priority',
                        border: OutlineInputBorder(),
                      ),
                      items: _priorities.map((priority) {
                        return DropdownMenuItem(value: priority, child: Text(priority));
                      }).toList(),
                      onChanged: (value) => setState(() => _selectedPriority = value!),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedAssignee,
                      decoration: const InputDecoration(
                        labelText: 'Assignee',
                        border: OutlineInputBorder(),
                      ),
                      items: _assignees.map((assignee) {
                        return DropdownMenuItem(value: assignee, child: Text(assignee));
                      }).toList(),
                      onChanged: (value) => setState(() => _selectedAssignee = value!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Due Date'),
                subtitle: Text(_selectedDueDate?.toString().substring(0, 10) ?? 'No due date'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    setState(() => _selectedDueDate = date);
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _isLoading ? null : () {
              _addTask();
              Navigator.pop(context);
            },
            child: _isLoading 
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator())
                : const Text('Add Task'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Management'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) => setState(() => _filterStatus = value),
            itemBuilder: (context) => _statuses.map((status) {
              return PopupMenuItem(value: status, child: Text(status));
            }).toList(),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.filter_list),
                  const SizedBox(width: 4),
                  Text(_filterStatus),
                ],
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('tasks').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  const Text('Please check your Firebase configuration'),
                ],
              ),
            );
          }
          
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final docs = snapshot.data!.docs;
          final filteredDocs = docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final status = data['status'] ?? 'pending';
            if (_filterStatus == 'All') return true;
            if (_filterStatus == 'Overdue') {
              return _isOverdue(data['dueDate']);
            }
            return status == _filterStatus.toLowerCase().replaceAll(' ', '_');
          }).toList();
          
          if (filteredDocs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.task_alt, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No tasks found'),
                  Text('Add a new task to get started'),
                ],
              ),
            );
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: filteredDocs.length,
            itemBuilder: (context, index) {
              final data = filteredDocs[index].data() as Map<String, dynamic>;
              final taskId = filteredDocs[index].id;
              final task = data['task'] ?? '';
              final description = data['description'] ?? '';
              final category = data['category'] ?? 'General';
              final priority = data['priority'] ?? 'Medium';
              final assignee = data['assignee'] ?? 'Self';
              final status = data['status'] ?? 'pending';
              final dueDate = data['dueDate'];
              final createdAt = data['createdAt'] as Timestamp?;
              final isOverdue = _isOverdue(dueDate);
              
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              task,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Checkbox(
                            value: status == 'completed',
                            onChanged: (value) {
                              _updateTaskStatus(taskId, value! ? 'completed' : 'pending');
                            },
                          ),
                        ],
                      ),
                      if (description.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          description,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getPriorityColor(priority).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              priority,
                              style: TextStyle(
                                color: _getPriorityColor(priority),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getStatusColor(status).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: TextStyle(
                                color: _getStatusColor(status),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (isOverdue)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'OVERDUE',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text('Category: $category'),
                      Text('Assignee: $assignee'),
                      if (dueDate != null)
                        Text(
                          'Due: ${DateTime.parse(dueDate).toString().substring(0, 10)}',
                          style: TextStyle(
                            color: isOverdue ? Colors.red : Colors.grey[600],
                            fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      if (createdAt != null)
                        Text(
                          'Created: ${createdAt.toDate().toString().substring(0, 10)}',
                          style: TextStyle(color: Colors.grey[500], fontSize: 12),
                        ),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'in_progress':
                          _updateTaskStatus(taskId, 'in_progress');
                          break;
                        case 'completed':
                          _updateTaskStatus(taskId, 'completed');
                          break;
                        case 'delete':
                          _deleteTask(taskId);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      if (status != 'completed')
                        const PopupMenuItem(
                          value: 'in_progress',
                          child: Text('Mark In Progress'),
                        ),
                      if (status != 'completed')
                        const PopupMenuItem(
                          value: 'completed',
                          child: Text('Mark Completed'),
                        ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete Task'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}