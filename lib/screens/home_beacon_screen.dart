import 'dart:async';
import 'package:flutter/material.dart';
import '../services/home_beacon_service.dart';

class HomeBeaconScreen extends StatefulWidget {
  const HomeBeaconScreen({super.key});
  @override
  State<HomeBeaconScreen> createState() => _HomeBeaconScreenState();
}

class _HomeBeaconScreenState extends State<HomeBeaconScreen> {
  final _service = HomeBeaconService();
  final _sender = TextEditingController();
  final _message = TextEditingController();
  String _category = 'idea';
  bool _loading = true;
  bool _sending = false;
  Timer? _refreshTimer;
  String? _error;
  List<Map<String, dynamic>> _feed = [];
  Map<String, dynamic> _config = {};

  bool get _feedbackEnabled => _config['feedback_enabled'] == true;
  bool get _maintenance => _config['maintenance_mode'] == true;

  @override
  void initState() {
    super.initState();
    _refresh();
    _refreshTimer = Timer.periodic(const Duration(minutes: 5), (_) => _refresh());
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _sender.dispose();
    _message.dispose();
    _service.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() { _loading = true; _error = null; });
    try {
      final values = await Future.wait([_service.fetchFeed(), _service.fetchConfig()]);
      if (!mounted) return;
      setState(() {
        _feed = values[0] as List<Map<String, dynamic>>;
        _config = values[1] as Map<String, dynamic>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = 'Could not reach Home Beacon. Check your connection and retry.'; _loading = false; });
    }
  }

  Future<void> _submit() async {
    final name = _sender.text.trim();
    final message = _message.text.trim();
    if (name.isEmpty || name.length > 80 || message.isEmpty || message.length > 1200) {
      _notice('Enter a sender name (up to 80 characters) and a message (up to 1,200 characters).');
      return;
    }
    setState(() => _sending = true);
    try {
      final accepted = await _service.submitFeedback(category: _category, message: message, senderName: name);
      if (!mounted) return;
      if (accepted) {
        _message.clear();
        _notice('Feedback submitted. Thank you.');
      } else {
        _notice('Feedback was not accepted. Please try again later.');
      }
    } catch (_) {
      if (mounted) _notice('Could not submit feedback. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _notice(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  String _date(dynamic value) {
    final parsed = DateTime.tryParse(value?.toString() ?? '');
    return parsed == null ? '' : parsed.toLocal().toString().substring(0, 16);
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _refresh,
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('HOME BEACON', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: const Color(0xffffb21a), letterSpacing: 2, fontWeight: FontWeight.bold)),
        Text('Announcements & feedback', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        if (_maintenance) Card(
          child: ListTile(
            leading: const Icon(Icons.construction, color: Colors.orange),
            title: const Text('Maintenance notice'),
            subtitle: Text((_config['maintenance_message'] ?? 'This service is currently under maintenance.').toString()),
          ),
        ),
        if (_loading) const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
        if (_error != null) Card(child: ListTile(
          leading: const Icon(Icons.cloud_off),
          title: Text(_error!),
          trailing: IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh)),
        )),
        if (!_loading && _error == null && _feed.isEmpty) const Card(child: ListTile(
          leading: Icon(Icons.campaign_outlined),
          title: Text('No active announcements'),
          subtitle: Text('Published house announcements will appear here.'),
        )),
        ..._feed.map((item) => Card(
          child: ListTile(
            isThreeLine: true,
            leading: const Icon(Icons.campaign, color: Color(0xffffb21a)),
            title: Text((item['title'] ?? 'Announcement').toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${(item['message'] ?? '').toString()}\n${_date(item['starts_at'])}'),
          ),
        )),
        if (_feedbackEnabled) ...[
          const SizedBox(height: 12),
          Text('SEND FEEDBACK', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: const Color(0xffffb21a), letterSpacing: 2, fontWeight: FontWeight.bold)),
          Card(child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              TextField(controller: _sender, maxLength: 80, decoration: const InputDecoration(labelText: 'Your name / project')),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: const [
                  DropdownMenuItem(value: 'idea', child: Text('Idea')),
                  DropdownMenuItem(value: 'issue', child: Text('Issue')),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: (value) => setState(() => _category = value ?? 'idea'),
              ),
              TextField(controller: _message, maxLength: 1200, maxLines: 4, decoration: const InputDecoration(labelText: 'Your feedback')),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, child: FilledButton.icon(
                onPressed: _sending ? null : _submit,
                icon: _sending ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send),
                label: const Text('Submit feedback'),
              )),
            ]),
          )),
        ] else if (!_loading && _error == null)
          const Card(child: ListTile(leading: Icon(Icons.feedback_outlined), title: Text('Feedback is currently disabled'), subtitle: Text('The house owner can enable feedback in Home Beacon Manage.'))),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Refresh Home Beacon')),
      ],
    ),
  );
}
