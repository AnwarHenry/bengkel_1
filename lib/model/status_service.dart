import 'package:bengkel_1/API/auth_api.dart';
import 'package:bengkel_1/model/service_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class StatusServisPage extends StatefulWidget {
  const StatusServisPage({super.key});
  static const id = "/status_servis";

  @override
  State<StatusServisPage> createState() => _StatusServisPageState();
}

class _StatusServisPageState extends State<StatusServisPage> {
  List<Servis> _servisList = [];
  bool _isLoading = true;
  int _selectedFilter = 0; // 0: Semua, 1: Pending, 2: Progress, 3: Selesai

  final Map<String, Color> _statusColors = {
    'pending': Colors.blue,
    'progress': Colors.orange,
    'completed': Colors.green,
    'dibatalkan': Colors.red,
  };

  final Map<String, String> _statusLabels = {
    'pending': 'Menunggu',
    'progress': 'Dalam Proses',
    'completed': 'Selesai',
    'dibatalkan': 'Dibatalkan',
  };

  @override
  void initState() {
    super.initState();
    _loadServisData();
  }

  Future<void> _loadServisData() async {
    try {
      final response = await AuthAPI.getServis();
      setState(() {
        _servisList = response.data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Servis> get _filteredServisList {
    if (_selectedFilter == 0) return _servisList;

    final statusMap = {1: 'pending', 2: 'progress', 3: 'completed'};

    final status = statusMap[_selectedFilter];
    return _servisList.where((servis) => servis.status == status).toList();
  }

  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true;
    });
    await _loadServisData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Status Servis",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter Section
          _buildFilterSection(),

          // Content
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      color: Colors.grey[50],
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip(0, "Semua", Icons.all_inclusive),
            _buildFilterChip(1, "Menunggu", Icons.access_time),
            _buildFilterChip(2, "Proses", Icons.build),
            _buildFilterChip(3, "Selesai", Icons.check_circle),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(int index, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16),
            const SizedBox(width: 4),
            Text(label),
          ],
        ),
        selected: _selectedFilter == index,
        onSelected: (selected) {
          setState(() {
            _selectedFilter = selected ? index : 0;
          });
        },
        selectedColor: Colors.blue[800],
        labelStyle: TextStyle(
          color: _selectedFilter == index ? Colors.white : Colors.black,
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: _filteredServisList.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredServisList.length,
              itemBuilder: (context, index) {
                return _buildServisCard(_filteredServisList[index]);
              },
            ),
    );
  }

  Widget _buildServisCard(Servis servis) {
    final statusColor = _statusColors[servis.status] ?? Colors.grey;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getStatusIcon(servis.status),
                    color: statusColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        servis.vehicleType,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        "ID: #${servis.id}",
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(
                    _statusLabels[servis.status] ?? servis.status,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: statusColor,
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Text(
              "Keluhan:",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 4),
            Text(servis.complaint, style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  "Dibuat: ${_formatDate(servis.createdAt)}",
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const Spacer(),
                Icon(Icons.update, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  "Diupdate: ${_formatDate(servis.updatedAt)}",
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            _selectedFilter == 0
                ? "Belum ada servis"
                : "Tidak ada servis dengan status ini",
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedFilter == 0
                ? "Mulai dengan membuat servis baru"
                : "Semua servis memiliki status berbeda",
            style: TextStyle(color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.access_time;
      case 'progress':
        return Icons.build;
      case 'completed':
        return Icons.check_circle;
      case 'dibatalkan':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd/MM/yy').format(date);
    } catch (e) {
      return dateString;
    }
  }
}
