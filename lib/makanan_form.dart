import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'api_service.dart';

class MakananFormPage extends StatefulWidget {
  final Map<String, dynamic>? makanan;

  const MakananFormPage({super.key, this.makanan});

  @override
  _MakananFormPageState createState() => _MakananFormPageState();
}

class _MakananFormPageState extends State<MakananFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _kategoriController = TextEditingController();
  final _hargaController = TextEditingController();
  final _deskripsiController = TextEditingController();
  
  String? _selectedKategori;
  final List<String> _kategoriList = [
    'Makanan Utama',
    'Minuman',
    'Cemilan',
    'Dessert',
    'Lainnya'
  ];
  
  File? _image;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  // Warna tema makanan modern
  static const Color _bgColor = Color(0xFFFFF8F0);
  static const Color _primaryOrange = Color(0xFFFF6B35);
  static const Color _accentGold = Color(0xFFFFB347);
  static const Color _accentRed = Color(0xFFE84855);
  static const Color _accentGreen = Color(0xFF2D936C);
  static const Color _textDark = Color(0xFF2D2D2D);
  static const Color _textLight = Color(0xFF8E8E93);
  static const Color _cardColor = Color(0xFFFFFFFF);
  static const Color _borderSubtle = Color(0xFFEEE6DD);

  @override
  void initState() {
    super.initState();
    if (widget.makanan != null) {
      _namaController.text = widget.makanan!['nama_makanan']?.toString() ?? '';
      
      final String kategori = widget.makanan!['kategori']?.toString() ?? '';
      if (_kategoriList.contains(kategori)) {
        _selectedKategori = kategori;
      } else if (kategori.isNotEmpty) {
        // If there's an existing category not in list, add it or default to Lainnya
        _kategoriList.add(kategori);
        _selectedKategori = kategori;
      }
      
      _hargaController.text = widget.makanan!['harga']?.toString() ?? '';
      _deskripsiController.text = widget.makanan!['deskripsi']?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 50,
      );
      if (pickedFile != null) {
        setState(() => _image = File(pickedFile.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Gagal mengambil gambar: $e",
                style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
            backgroundColor: _accentRed,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  void _saveData() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      bool success = await ApiService().saveMakanan(
        nama: _namaController.text.trim(),
        kategori: _selectedKategori ?? '',
        harga: _hargaController.text.trim(),
        deskripsi: _deskripsiController.text.trim(),
        image: _image,
        id: widget.makanan?['id'],
      );

      if (mounted) {
        setState(() => _isLoading = false);

        if (success) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("✓ Berhasil disimpan",
                  style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
              backgroundColor: _accentGreen,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("✗ Gagal menyimpan data",
                  style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
              backgroundColor: _accentRed,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      }
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderSubtle, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16, color: _textDark),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: _textLight, fontWeight: FontWeight.w600, fontSize: 14),
          prefixIcon: Padding(
            padding: EdgeInsets.only(bottom: maxLines > 1 ? (maxLines * 12.0) : 0),
            child: Icon(icon, color: _primaryOrange, size: 22),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          errorStyle: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFFE84855)),
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.makanan != null;

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isEdit
                      ? [_accentGold, const Color(0xFFFFCA7A)]
                      : [_primaryOrange, const Color(0xFFFF8F5E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: (isEdit ? _accentGold : _primaryOrange).withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(isEdit ? Icons.edit_rounded : Icons.add_rounded,
                  size: 20, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Text(
              isEdit ? "Edit Makanan" : "Tambah Makanan",
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: _textDark),
            ),
          ],
        ),
        backgroundColor: _bgColor,
        foregroundColor: _textDark,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Label section
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_primaryOrange.withValues(alpha: 0.1), _accentGold.withValues(alpha: 0.1)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.restaurant_menu, size: 16, color: _primaryOrange),
                    const SizedBox(width: 8),
                    const Text("Informasi Makanan",
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: _primaryOrange,
                            letterSpacing: 0.5)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Form Inputs
              _buildTextField(
                controller: _namaController,
                label: "Nama Makanan",
                icon: Icons.fastfood_rounded,
                validator: (value) =>
                    value == null || value.trim().isEmpty ? "Nama harus diisi" : null,
              ),
              
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _borderSubtle, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: DropdownButtonFormField<String>(
                  value: _selectedKategori,
                  dropdownColor: _cardColor,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _textLight),
                  style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16, color: _textDark),
                  decoration: const InputDecoration(
                    labelText: "Kategori",
                    labelStyle: TextStyle(color: _textLight, fontWeight: FontWeight.w600, fontSize: 14),
                    prefixIcon: Icon(Icons.category_rounded, color: _primaryOrange, size: 22),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    errorStyle: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFFE84855)),
                  ),
                  items: _kategoriList.map((String category) {
                    return DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedKategori = newValue;
                    });
                  },
                  validator: (value) =>
                      value == null || value.isEmpty ? "Kategori harus dipilih" : null,
                ),
              ),

              _buildTextField(
                controller: _hargaController,
                label: "Harga",
                icon: Icons.payments_rounded,
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value == null || value.trim().isEmpty ? "Harga harus diisi" : null,
              ),

              _buildTextField(
                controller: _deskripsiController,
                label: "Deskripsi",
                icon: Icons.description_rounded,
                maxLines: 3,
                validator: (value) =>
                    value == null || value.trim().isEmpty ? "Deskripsi harus diisi" : null,
              ),

              const SizedBox(height: 8),

              // Label foto
              const Text("Foto Makanan",
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: _textDark)),
              const SizedBox(height: 4),
              const Text("Tambahkan foto makanan agar lebih menarik",
                  style: TextStyle(fontSize: 12, color: _textLight)),
              const SizedBox(height: 12),

              // Area foto modern
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _image != null ? _primaryOrange.withValues(alpha: 0.3) : _borderSubtle,
                      width: _image != null ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: _image != null
                      ? Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.file(_image!, fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                            ),
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.edit, color: Colors.white, size: 16),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [_primaryOrange.withValues(alpha: 0.1), _accentGold.withValues(alpha: 0.1)],
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(Icons.add_a_photo_rounded, size: 30, color: _primaryOrange),
                            ),
                            const SizedBox(height: 12),
                            const Text("Tap untuk pilih foto",
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                    color: _textLight)),
                            const SizedBox(height: 4),
                            Text("JPG, PNG maks 5MB",
                                style: TextStyle(fontSize: 11, color: _textLight.withValues(alpha: 0.7))),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 36),

              // Tombol Simpan
              SizedBox(
                width: double.infinity,
                height: 56,
                child: GestureDetector(
                  onTap: _isLoading ? null : _saveData,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _isLoading
                            ? [_primaryOrange.withValues(alpha: 0.5), const Color(0xFFFF8F5E).withValues(alpha: 0.5)]
                            : [_primaryOrange, const Color(0xFFFF8F5E)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: _isLoading
                          ? []
                          : [
                              BoxShadow(
                                color: _primaryOrange.withValues(alpha: 0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                    ),
                    child: Center(
                      child: _isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.save_rounded, color: Colors.white, size: 20),
                                SizedBox(width: 8),
                                Text("Simpan Data",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700)),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
