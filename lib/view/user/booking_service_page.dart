import 'package:bengkel_1/API/auth_api.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BookingServisPage extends StatefulWidget {
  const BookingServisPage({super.key});
  static const id = "/booking_servis";

  @override
  State<BookingServisPage> createState() => _BookingServisPageState();
}

class _BookingServisPageState extends State<BookingServisPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _vehicleTypeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String? _selectedService;
  DateTime? _selectedDate;
  bool _isLoading = false;

  final List<String> _serviceTypes = [
    'Servis Berkala',
    'Ganti Oli',
    'Tune Up',
    'Perbaikan Mesin',
    'Ganti Ban',
    'Service Rem',
    'Service Elektrikal',
  ];

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(DateTime.now().year + 1),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('dd MMMM yyyy').format(picked);
      });
    }
  }

  Future<void> _submitBooking() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final response = await AuthAPI.createBooking(
          bookingDate: DateFormat('yyyy-MM-dd').format(_selectedDate!),
          vehicleType: _vehicleTypeController.text,
          description: _descriptionController.text,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message),
            backgroundColor: Colors.green,
          ),
        );

        // Reset form
        _formKey.currentState!.reset();
        _dateController.clear();
        _selectedDate = null;
        _selectedService = null;
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuat booking: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Booking Servis',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(),
              const SizedBox(height: 30),

              // Form Booking
              _buildBookingForm(),
              const SizedBox(height: 30),

              // Submit Button
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.calendar_today, color: Colors.blue[800], size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Booking servis Anda dengan mudah',
                  style: TextStyle(
                    color: Colors.blue[800],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBookingForm() {
    return Column(
      children: [
        // Jenis Servis
        DropdownButtonFormField<String>(
          initialValue: _selectedService,
          decoration: InputDecoration(
            labelText: 'Jenis Servis',
            labelStyle: const TextStyle(color: Colors.blue),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.blue, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            prefixIcon: const Icon(Icons.build, color: Colors.blue),
          ),
          items: _serviceTypes.map((String value) {
            return DropdownMenuItem<String>(value: value, child: Text(value));
          }).toList(),
          onChanged: (String? newValue) {
            setState(() {
              _selectedService = newValue;
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Pilih jenis servis';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),

        // Tanggal Booking
        TextFormField(
          controller: _dateController,
          decoration: InputDecoration(
            labelText: 'Tanggal Booking',
            labelStyle: const TextStyle(color: Colors.blue),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.blue, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            prefixIcon: const Icon(Icons.calendar_today, color: Colors.blue),
            suffixIcon: IconButton(
              icon: const Icon(Icons.arrow_drop_down, color: Colors.blue),
              onPressed: () => _selectDate(context),
            ),
          ),
          readOnly: true,
          onTap: () => _selectDate(context),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Pilih tanggal booking';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),

        // Jenis Kendaraan
        TextFormField(
          controller: _vehicleTypeController,
          decoration: InputDecoration(
            labelText: 'Jenis Kendaraan',
            labelStyle: const TextStyle(color: Colors.blue),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.blue, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            prefixIcon: const Icon(Icons.motorcycle_sharp, color: Colors.blue),
            hintText: 'Contoh: Honda Beat',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Masukkan jenis kendaraan';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),

        // Deskripsi
        TextFormField(
          controller: _descriptionController,
          decoration: InputDecoration(
            labelText: 'Keluhan/Deskripsi',
            labelStyle: const TextStyle(color: Colors.blue),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.blue, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            prefixIcon: const Icon(Icons.description, color: Colors.blue),
          ),
          maxLines: 3,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Masukkan deskripsi keluhan';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitBooking,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[800],
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 3,
        ),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
                'Booking Sekarang',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }
}
