import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../core/app_provider.dart';
import '../core/models/room_model.dart';
import '../core/theme.dart';

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }

    double value = double.parse(newValue.text);
    final formatter = NumberFormat("#,###", "id_ID");
    String newText = formatter.format(value);

    return newValue.copyWith(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length));
  }
}

class DetailScreen extends StatefulWidget {
  final int roomId;
  const DetailScreen({super.key, required this.roomId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late RoomModel _room;

  // Controllers
  final _tenantController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emergencyController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _tenantDetailController = TextEditingController();
  final _paidController = TextEditingController();

  // State
  String _selectedTenantType = 'mahasiswa';
  DateTime? _startDate;
  DateTime? _leaseEndDate;
  DateTime? _paidUntil;
  String? _currentImage;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<AppProvider>(context, listen: false);
    _room = provider.rooms.firstWhere((r) => r.id == widget.roomId);

    // Init values
    _tenantController.text = _room.tenant;
    _phoneController.text = _room.phone;
    _emergencyController.text = _room.emergencyContact;
    _emergencyPhoneController.text = _room.emergencyContactPhone;
    _tenantDetailController.text = _room.tenantDetail;
    _paidController.text = _room.paid.toInt().toString();

    if (_room.startDate.isNotEmpty) {
      _startDate = DateTime.tryParse(_room.startDate);
    }
    if (_room.leaseEndDate.isNotEmpty) {
      _leaseEndDate = DateTime.tryParse(_room.leaseEndDate);
    }
    if (_room.paidUntil.isNotEmpty) {
      _paidUntil = DateTime.tryParse(_room.paidUntil);
    }
    if (_room.tenantType.isNotEmpty) _selectedTenantType = _room.tenantType;
    _currentImage = _room.roomImage;
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _currentImage = image.path;
      });
    }
  }

  Future<void> _pickPaymentProof() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _room.paymentProofs.add(
          PaymentProof(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            name: 'Bukti TF',
            date: DateTime.now().toString(),
            url: image.path,
          ),
        );
      });
    }
  }

  void _saveChanges() {
    final provider = Provider.of<AppProvider>(context, listen: false);

    final updatedRoom = RoomModel(
      id: _room.id,
      number: _room.number,
      floor: _room.floor,
      type: _room.type,
      price: _room.price,
      roomImage: _currentImage,
      // Updated fields
      tenant: _tenantController.text,
      phone: _phoneController.text,
      emergencyContact: _emergencyController.text,
      emergencyContactPhone: _emergencyPhoneController.text,
      tenantDetail: _tenantDetailController.text,
      paid: double.tryParse(
              _paidController.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
          0,
      tenantType: _selectedTenantType,
      startDate: _startDate?.toIso8601String().split('T')[0] ?? '',
      leaseEndDate: _leaseEndDate?.toIso8601String().split('T')[0] ?? '',
      paidUntil: _paidUntil?.toIso8601String().split('T')[0] ?? '',
      status: _tenantController.text.isNotEmpty ? 'occupied' : 'empty',
      paymentProofs: _room.paymentProofs,
    );

    provider.updateRoom(updatedRoom);
    Navigator.pop(context);
  }

  Future<void> _endLease() async {
    // Confirmation
    bool? confirm = await showDialog(
      context: context,
      builder: (context) {
        bool isEarly = false;
        if (_leaseEndDate != null && _leaseEndDate!.isAfter(DateTime.now())) {
          isEarly = true;
        }

        return AlertDialog(
          title: Text(isEarly ? 'Akhiri Sewa Lebih Awal?' : 'Akhiri Sewa'),
          content: Text(isEarly
              ? 'Masa sewa belum berakhir. Apakah anda yakin ingin mengakhiri sewa? Data penghuni akan dipindahkan ke Riwayat.'
              : 'Apakah anda yakin ingin mengakhiri sewa? Data penghuni akan dipindahkan ke Riwayat.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child:
                  const Text('Ya, Akhiri', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      final provider = Provider.of<AppProvider>(context, listen: false);
      await provider.endLease(widget.roomId);
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _pickDate(Function(DateTime) onSelect) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => onSelect(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPaidOff = _room.isFullyPaid;

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
      ),
      child: Stack(
        children: [
          Column(
            children: [
              // Hero Image
              SizedBox(
                height: 250,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _currentImage != null
                        ? (_currentImage!.startsWith('http')
                            ? Image.network(_currentImage!, fit: BoxFit.cover)
                            : Image.file(
                                File(_currentImage!),
                                fit: BoxFit.cover,
                              ))
                        : Container(
                            color: Colors.grey[300],
                            child: const Icon(
                              Icons.home,
                              size: 64,
                              color: Colors.grey,
                            ),
                          ),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Colors.black54, Colors.transparent],
                        ),
                      ),
                    ),

                    // Upload Button
                    Positioned(
                      bottom: 80,
                      right: 24,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white24),
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),

                    Positioned(
                      bottom: 24,
                      left: 24,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kamar ${_room.number}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                color: Colors.white70,
                                size: 14,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'KOS Kita Reulet, Aceh',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 24,
                      right: 24,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ],
                ),
              ),

              // Form Content
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    // Info Grid (AC Toggle)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              bool isAc = _room.type == 'ac';
                              // Toggle logic
                              _room = RoomModel.fromMap({
                                ..._room.toMap(),
                                'type': isAc ? 'non-ac' : 'ac',
                                'price': isAc ? 8000000.0 : 10000000.0,
                              });
                            });
                          },
                          child: _buildInfoChip(
                            Icons.air,
                            _room.type == 'ac' ? 'AC (Tap)' : 'Non-AC',
                            _room.type == 'ac',
                            isInteractive: true,
                          ),
                        ),
                        _buildInfoChip(Icons.bed, 'Kasur', true),
                        _buildInfoChip(Icons.person, '1 Org', true),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Harga Sewa',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              NumberFormat.currency(
                                locale: 'id',
                                symbol: 'Rp ',
                                decimalDigits: 0,
                              ).format(_room.price),
                              style: TextStyle(
                                color: AppTheme.accent,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Tenant Form
                    Text(
                      'Informasi Penyewa',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      controller: _tenantController,
                      label: 'Nama Lengkap',
                      icon: Icons.person_outline,
                      theme: theme,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _phoneController,
                      label: 'No. HP Penyewa',
                      icon: Icons.phone_outlined,
                      theme: theme,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                    const SizedBox(height: 12),

                    // Emergency Contact Dropdown
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: AppTheme.danger.withOpacity(0.5)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded,
                              color: AppTheme.danger, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Kontak Darurat',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.danger,
                                  ),
                                ),
                                DropdownButtonFormField<String>(
                                  initialValue: ['Ayah', 'Ibu', 'Keluarga', 'Lainnya']
                                          .contains(_emergencyController.text)
                                      ? _emergencyController.text
                                      : null, // Handle custom values if any
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                    border: InputBorder.none,
                                  ),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: theme.textTheme.bodyMedium?.color,
                                  ),
                                  hint: const Text('Pilih Hubungan'),
                                  items: ['Ayah', 'Ibu', 'Keluarga', 'Lainnya']
                                      .map((e) => DropdownMenuItem(
                                          value: e, child: Text(e)))
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      _emergencyController.text = val;
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Emergency Phone
                    _buildTextField(
                      controller: _emergencyPhoneController,
                      label: 'No. HP Keluarga/Ortu',
                      icon: Icons.contact_phone_outlined,
                      theme: theme,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),

                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDatePicker(
                            label: 'Tgl Masuk',
                            date: _startDate,
                            onTap: () => _pickDate((d) {
                              _startDate = d;
                              // Auto calculate 1 year lease & 90 days due
                              _leaseEndDate = d.add(const Duration(days: 365));
                              _paidUntil = d.add(const Duration(days: 90));
                            }),
                            theme: theme,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDatePicker(
                            label: 'Rencana Keluar',
                            date: _leaseEndDate,
                            onTap: () => _pickDate((d) => _leaseEndDate = d),
                            theme: theme,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),
                    // Payment Section
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: theme.dividerColor.withOpacity(0.1),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Pembayaran',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isPaidOff
                                      ? Colors.green.withOpacity(0.2)
                                      : Colors.red.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  isPaidOff ? 'LUNAS' : 'BELUM LUNAS',
                                  style: TextStyle(
                                    color:
                                        isPaidOff ? Colors.green : Colors.red,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Payment Bar Chart
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: (_room.paid / _room.price).clamp(0.0, 1.0),
                              backgroundColor: Colors.grey[300],
                              color: isPaidOff ? Colors.green : AppTheme.accent,
                              minHeight: 10,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Terbayar: ${NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(_room.paid)}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                'Sisa: ${NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(_room.price - _room.paid)}',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.red[300],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),
                          _buildDatePicker(
                            label: 'Lunas Sampai Tanggal',
                            date: _paidUntil,
                            onTap: () => _pickDate((d) => _paidUntil = d),
                            theme: theme,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Terbayar',
                                style: TextStyle(color: Colors.grey),
                              ),
                              SizedBox(
                                width: 150,
                                child: TextField(
                                  controller: _paidController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    CurrencyInputFormatter(),
                                  ],
                                  textAlign: TextAlign.right,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: const InputDecoration(
                                    prefixText: 'Rp ',
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),
                          const Divider(),
                          // Payment Proof Upload
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Bukti Pembayaran',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: _pickPaymentProof,
                                icon: const Icon(Icons.upload_file, size: 16),
                                label: const Text('Upload'),
                              ),
                            ],
                          ),
                          if (_room.paymentProofs.isNotEmpty)
                            SizedBox(
                              height: 80,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: _room.paymentProofs.length,
                                itemBuilder: (context, index) {
                                  final proof = _room.paymentProofs[index];
                                  return GestureDetector(
                                    onTap: () {
                                      showDialog(
                                        context: context,
                                        builder: (_) => Dialog(
                                          child: proof.url.startsWith('http')
                                              ? Image.network(proof.url)
                                              : Image.file(File(proof.url)),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 80,
                                      margin: const EdgeInsets.only(right: 8),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        color: Colors.grey[200],
                                        image: proof.url.startsWith('http')
                                            ? DecorationImage(
                                                image: NetworkImage(proof.url),
                                                fit: BoxFit.cover,
                                              )
                                            : DecorationImage(
                                                image:
                                                    FileImage(File(proof.url)),
                                                fit: BoxFit.cover,
                                              ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    if (_room.status == 'occupied')
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _endLease,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.danger),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Akhiri Sesi Sewa',
                            style: TextStyle(
                              color: AppTheme.danger,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 100), // Bottom padding
                  ],
                ),
              ),
            ],
          ),

          // Sticky Bottom Button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.cardColor.withOpacity(0.9),
                border: Border(
                  top: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
                ),
              ),
              child: ElevatedButton(
                onPressed: _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 5,
                  shadowColor: AppTheme.accent.withOpacity(0.4),
                ),
                child: const Text(
                  'Simpan Perubahan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required ThemeData theme,
    bool isWarning = false,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    final color = isWarning
        ? AppTheme.danger
        : (theme.brightness == Brightness.dark ? Colors.white : Colors.black);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: isWarning
            ? Border.all(color: AppTheme.danger.withOpacity(0.5))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: isWarning ? AppTheme.danger : Colors.grey,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isWarning ? AppTheme.danger : Colors.grey,
                    letterSpacing: 0.5,
                  ),
                ),
                TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  inputFormatters: inputFormatters,
                  style: TextStyle(fontWeight: FontWeight.bold, color: color),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
    required ThemeData theme,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              date != null ? DateFormat('dd MMM yyyy').format(date) : '-',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: theme.textTheme.bodyMedium?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(
    IconData icon,
    String label,
    bool isActive, {
    bool isInteractive = false,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isActive
                ? AppTheme.accent.withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: isActive ? Border.all(color: AppTheme.accent) : null,
            boxShadow: isInteractive && isActive
                ? [
                    BoxShadow(
                      color: AppTheme.accent.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Icon(
            icon,
            color: isActive ? AppTheme.accent : Colors.grey,
            size: 20,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}
