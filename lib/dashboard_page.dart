import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';
import 'chat_page.dart';
import 'makanan_form.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<dynamic> allMakanan = [];
  List<dynamic> filteredMakanan = [];
  final TextEditingController searchController = TextEditingController();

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

  void refreshData() async {
    final data = await ApiService().fetchMakanan();
    if (mounted) {
      setState(() {
        allMakanan = data;
        filteredMakanan = data;
      });
    }
  }

  void filterData(String query) {
    setState(() {
      filteredMakanan = allMakanan
          .where((item) => item['nama_makanan']
              .toString()
              .toLowerCase()
              .contains(query.toLowerCase()))
          .toList();
    });
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _buildModernDialog(
        title: "Keluar Aplikasi",
        content: "Apakah kamu yakin ingin keluar?",
        confirmText: "Keluar",
        confirmColor: _accentRed,
        icon: Icons.logout_rounded,
        onConfirm: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('token');
          if (ctx.mounted) {
            Navigator.pushNamedAndRemoveUntil(ctx, '/', (route) => false);
          }
        },
      ),
    );
  }

  void _confirmDelete(int id, String nama) {
    showDialog(
      context: context,
      builder: (ctx) => _buildModernDialog(
        title: "Hapus Makanan",
        content: "Apakah yakin ingin menghapus '$nama'?",
        confirmText: "Hapus",
        confirmColor: _accentRed,
        icon: Icons.delete_outline_rounded,
        onConfirm: () async {
          bool success = await ApiService().deleteMakanan(id);
          if (mounted) {
            Navigator.pop(ctx);
            if (success) {
              refreshData();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text("✓ Data berhasil dihapus",
                      style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
                  backgroundColor: _accentGreen,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              );
            }
          }
        },
      ),
    );
  }

  Widget _buildModernDialog({
    required String title,
    required String content,
    required String confirmText,
    required Color confirmColor,
    required IconData icon,
    required VoidCallback onConfirm,
  }) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: confirmColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: confirmColor, size: 28),
            ),
            const SizedBox(height: 16),
            Text(title,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700, color: _textDark)),
            const SizedBox(height: 8),
            Text(content,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: _textLight)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: _bgColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _borderSubtle, width: 1),
                      ),
                      child: const Center(
                          child: Text("Batal",
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: _textDark))),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: onConfirm,
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: confirmColor,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: confirmColor.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                          child: Text(confirmText,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: Colors.white))),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    refreshData();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B35), Color(0xFFFF8F5E)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: _primaryOrange.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.restaurant_rounded, size: 22, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("FoodieApp",
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 20,
                                color: _textDark)),
                        Text("Kelola data makanan",
                            style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                                color: _textLight)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _confirmLogout(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _accentRed.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.logout_rounded, size: 20, color: _accentRed),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Search bar modern
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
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
                child: TextField(
                  controller: searchController,
                  onChanged: filterData,
                  style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: _textDark),
                  decoration: InputDecoration(
                    hintText: "Cari makanan...",
                    hintStyle: TextStyle(color: _textLight, fontWeight: FontWeight.w500),
                    prefixIcon: Icon(Icons.search_rounded, color: _primaryOrange),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Header jumlah data
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [_primaryOrange.withValues(alpha: 0.1), _accentGold.withValues(alpha: 0.1)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.restaurant_menu, size: 14, color: _primaryOrange),
                        const SizedBox(width: 6),
                        Text(
                          "${filteredMakanan.length} Menu",
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: _primaryOrange),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // List data
            Expanded(
              child: filteredMakanan.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: _primaryOrange.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Center(
                              child: Text("🍽", style: TextStyle(fontSize: 38)),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text("Belum ada data makanan",
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: _textLight,
                                  fontSize: 15)),
                          const SizedBox(height: 6),
                          Text("Tap + untuk menambah makanan baru",
                              style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  color: _textLight.withValues(alpha: 0.7),
                                  fontSize: 13)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: filteredMakanan.length,
                      itemBuilder: (context, index) {
                        final item = filteredMakanan[index];
                        return _buildMakananCard(item);
                      },
                    ),
            ),
          ],
        ),
      ),
      // FAB modern
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Tombol Chat
          GestureDetector(
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const ChatPage())),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _primaryOrange.withValues(alpha: 0.2), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Text("🍳", style: TextStyle(fontSize: 22)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Tombol Tambah
          GestureDetector(
            onTap: () async {
              bool? added = await Navigator.push(
                  context, MaterialPageRoute(builder: (_) => MakananFormPage()));
              if (added == true) refreshData();
            },
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF6B35), Color(0xFFFF8F5E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: _primaryOrange.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(Icons.add_rounded, size: 28, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMakananCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderSubtle, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Gambar
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: item['gambar'] != null
                  ? Image.network(
                      "${ApiService().baseUrl}/uploads/${item['gambar']}",
                      fit: BoxFit.cover,
                      width: 64,
                      height: 64,
                    )
                  : Container(
                      color: _primaryOrange.withValues(alpha: 0.08),
                      child: const Center(
                        child: Text("🍽", style: TextStyle(fontSize: 28)),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 14),
          // Nama
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['nama_makanan'] ?? '',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15, color: _textDark),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.restaurant, size: 12, color: _primaryOrange.withValues(alpha: 0.6)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(item['kategori'] ?? "Makanan",
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: _textLight),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  "Rp ${item['harga'] ?? '0'}",
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13, color: _accentGreen),
                ),
                if (item['deskripsi'] != null && item['deskripsi'].toString().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item['deskripsi'],
                    style: TextStyle(
                        fontSize: 11,
                        color: _textLight.withValues(alpha: 0.8)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          // Action buttons
          _buildActionBtn(Icons.edit_rounded, _accentGold, () async {
            bool? updated = await Navigator.push(context,
                MaterialPageRoute(builder: (_) => MakananFormPage(makanan: item)));
            if (updated == true) refreshData();
          }),
          const SizedBox(width: 8),
          _buildActionBtn(Icons.delete_outline_rounded, _accentRed,
              () => _confirmDelete(item['id'], item['nama_makanan'])),
        ],
      ),
    );
  }

  Widget _buildActionBtn(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}