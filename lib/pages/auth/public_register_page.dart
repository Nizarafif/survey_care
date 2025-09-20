import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/public_user_provider.dart';

class PublicRegisterPage extends StatefulWidget {
  const PublicRegisterPage({super.key});

  @override
  State<PublicRegisterPage> createState() => _PublicRegisterPageState();
}

class _PublicRegisterPageState extends State<PublicRegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _placeController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  DateTime? _dateOfBirth;

  @override
  void dispose() {
    _nameController.dispose();
    _placeController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<PublicUserProvider>(context);

    return PopScope(
      canPop: provider.isRegistered,
      onPopInvoked: (didPop) {
        if (!provider.isRegistered && !didPop) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Selesaikan registrasi terlebih dahulu')),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Registrasi Pengguna'),
          backgroundColor: theme.primaryColor,
          elevation: 4,
          foregroundColor: Colors.white,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Silakan lengkapi data berikut untuk mengisi survei.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),

                // Name
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),

                // Place of birth
                TextFormField(
                  controller: _placeController,
                  decoration: const InputDecoration(
                    labelText: 'Tempat Lahir',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Tempat lahir wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),

                // Date of birth
                InkWell(
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Lahir',
                      border: OutlineInputBorder(),
                    ),
                    child: Text(
                      _dateOfBirth == null
                          ? 'Pilih tanggal'
                          : '${_dateOfBirth!.day.toString().padLeft(2, '0')}-${_dateOfBirth!.month.toString().padLeft(2, '0')}-${_dateOfBirth!.year}',
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Address
                TextFormField(
                  controller: _addressController,
                  minLines: 2,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Alamat',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Alamat wajib diisi'
                      : null,
                ),
                const SizedBox(height: 20),

                // Submit
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        provider.isLoading ? null : () => _submit(provider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(provider.isLoading ? 'Menyimpan...' : 'Daftar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = DateTime(now.year - 20, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _dateOfBirth = picked;
      });
    }
  }

  Future<void> _submit(PublicUserProvider provider) async {
    if (_formKey.currentState == null || !_formKey.currentState!.validate()) {
      return;
    }
    if (_dateOfBirth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih tanggal lahir')),
      );
      return;
    }

    try {
      await provider.register(
        name: _nameController.text.trim(),
        placeOfBirth: _placeController.text.trim(),
        dateOfBirth: _dateOfBirth!,
        address: _addressController.text.trim(),
      );
      if (mounted) {
        Navigator.pop(context); // Kembali ke halaman sebelumnya (survey)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registrasi berhasil')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal registrasi: $e')),
      );
    }
  }
}
