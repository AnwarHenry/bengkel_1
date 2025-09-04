import 'package:bengkel_1/API/auth_api.dart';
import 'package:bengkel_1/model/riwayat_servis.dart';
import 'package:flutter/material.dart';

class BuatServisPage extends StatefulWidget {
  const BuatServisPage({super.key});
  static const id = "/buat_servis";

  @override
  State<BuatServisPage> createState() => _BuatServisPageState();
}

class _BuatServisPageState extends State<BuatServisPage> {
  String? selectedVehicle;
  final TextEditingController complaintController = TextEditingController();
  bool isLoading = false;

  Future<void> _submitService() async {
    if (selectedVehicle == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Silakan pilih jenis kendaraan")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final servis = await AuthAPI.createServis(
        vehicleType: selectedVehicle!,
        complaint: complaintController.text,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Service berhasil ditambahkan!")),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RiwayatServisPage()),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal menambahkan service: $e")));
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Buat Service"),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              initialValue: selectedVehicle,
              items: const [
                DropdownMenuItem(
                  value: "Motor Bebek",
                  child: Text("Motor Bebek"),
                ),
                DropdownMenuItem(
                  value: "Motor Matic",
                  child: Text("Motor Matic"),
                ),
                DropdownMenuItem(
                  value: "Motor Sport",
                  child: Text("Motor Sport"),
                ),
                DropdownMenuItem(
                  value: "Motor Trail",
                  child: Text("Motor Trail"),
                ),
              ],
              hint: const Text("Pilih Jenis Kendaraan"),
              onChanged: (value) => setState(() => selectedVehicle = value),
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: complaintController,
              decoration: const InputDecoration(
                labelText: "Deskripsi Masalah",
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.grey,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: isLoading ? null : _submitService,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[800],
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Buat Service"),
            ),
          ],
        ),
      ),
    );
  }
}
