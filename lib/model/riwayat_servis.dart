import 'package:bengkel_1/API/auth_api.dart';
import 'package:bengkel_1/model/service_model.dart';
import 'package:flutter/material.dart';

class RiwayatServisPage extends StatefulWidget {
  const RiwayatServisPage({super.key});
  static const id = "/riwayat_servis";

  @override
  State<RiwayatServisPage> createState() => _RiwayatServisPageState();
}

class _RiwayatServisPageState extends State<RiwayatServisPage> {
  List<Servis> _servisList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRiwayatServis();
  }

  Future<void> _loadRiwayatServis() async {
    try {
      final response = await AuthAPI.getRiwayatServis();
      setState(() {
        _servisList = response.data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal memuat riwayat: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Riwayat Service"),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _servisList.isEmpty
          ? const Center(child: Text("Belum ada riwayat service"))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _servisList.length,
              itemBuilder: (context, index) {
                final servis = _servisList[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    title: Text(servis.vehicleType),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(servis.complaint),
                        Text("Status: ${servis.status}"),
                        Text("Tanggal: ${servis.createdAt}"),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
