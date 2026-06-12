// lib/screens/admin/admin_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/admin_provider.dart';
import 'admin_products_tab.dart';
import 'admin_orders_tab.dart';
import 'admin_login_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<AdminProvider>();
      p.loadProducts();
      p.loadOrders();
      // Слушаем ошибки и показываем SnackBar
      p.addListener(_onProviderChange);
    });
  }

  @override
  void dispose() {
    context.read<AdminProvider>().removeListener(_onProviderChange);
    super.dispose();
  }

  void _onProviderChange() {
    final p = context.read<AdminProvider>();
    if (p.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(p.error!),
        backgroundColor: const Color(0xFFEA4335),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
      p.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F9),
      body: SafeArea(
        child: Column(
          children: [
            // Шапка
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: Row(children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE91E8C).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.admin_panel_settings_rounded,
                      color: Color(0xFFE91E8C), size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Панель администратора',
                            style: GoogleFonts.spaceGrotesk(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1C1E21))),
                        Text('Beauty Hall',
                            style: GoogleFonts.inter(
                                fontSize: 12,
                                color: const Color(0xFF9CA3AF))),
                      ]),
                ),
                IconButton(
                  onPressed: () {
                    provider.logout();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AdminLoginScreen()),
                      (_) => false,
                    );
                  },
                  icon: const Icon(Icons.logout_rounded,
                      color: Color(0xFF6B7280), size: 22),
                  tooltip: 'Выйти',
                ),
              ]),
            ),

            Expanded(
              child: _tab == 0
                  ? const AdminProductsTab()
                  : const AdminOrdersTab(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE91E8C).withOpacity(0.12),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.inventory_2_outlined),
            selectedIcon: const Icon(Icons.inventory_2_rounded,
                color: Color(0xFFE91E8C)),
            label: 'Товары',
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long_rounded,
                color: Color(0xFFE91E8C)),
            label: 'Заказы',
          ),
        ],
      ),
    );
  }
}
