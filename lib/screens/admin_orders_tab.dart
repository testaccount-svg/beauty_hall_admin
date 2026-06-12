// lib/screens/admin/admin_orders_tab.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/admin_provider.dart';
import '../../models/order_model.dart';
import '../../widgets/order_status_badge.dart';

class AdminOrdersTab extends StatelessWidget {
  const AdminOrdersTab({super.key});

  static const _statuses = [
    {'value': 'pending',   'label': 'Ожидает'},
    {'value': 'confirmed', 'label': 'Подтверждён'},
    {'value': 'shipping',  'label': 'В доставке'},
    {'value': 'delivered', 'label': 'Доставлен'},
    {'value': 'cancelled', 'label': 'Отменён'},
  ];

  Future<void> _changeStatus(
      BuildContext context, AdminProvider provider, OrderModel order) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Изменить статус заказа',
                  style: GoogleFonts.spaceGrotesk(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1C1E21))),
              Text('Заказ #${order.id}',
                  style: GoogleFonts.inter(
                      fontSize: 13, color: const Color(0xFF9CA3AF))),
              const SizedBox(height: 16),
              ..._statuses.map((s) {
                final isCurrent = order.status == s['value'];
                final color = Color(OrderModel.statusColor(s['value']!));
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isCurrent
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: color,
                      size: 20,
                    ),
                  ),
                  title: Text(s['label']!,
                      style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: isCurrent
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isCurrent
                              ? color
                              : const Color(0xFF374151))),
                  onTap: () => Navigator.pop(ctx, s['value']),
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );

    if (picked != null && picked != order.status && order.id != null) {
      await provider.updateOrderStatus(order.id!, picked);
    }
  }

  Future<void> _confirmDelete(BuildContext context, AdminProvider provider,
      OrderModel order) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Удалить заказ?',
            style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700)),
        content: Text('Заказ #${order.id} будет удалён.',
            style: GoogleFonts.inter(
                fontSize: 14, color: const Color(0xFF6B7280))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('Отмена',
                  style:
                      GoogleFonts.inter(color: const Color(0xFF6B7280)))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Удалить',
                  style: GoogleFonts.inter(
                      color: const Color(0xFFEA4335),
                      fontWeight: FontWeight.w600))),
        ],
      ),
    );
    if (ok == true && order.id != null) {
      await provider.deleteOrder(order.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();
    final orders = provider.orders;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Row(children: [
            Expanded(
              child: Text('Заказы (${orders.length})',
                  style: GoogleFonts.spaceGrotesk(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1C1E21))),
            ),
            IconButton(
              onPressed: provider.loadOrders,
              icon: const Icon(Icons.refresh_rounded,
                  color: Color(0xFF6B7280)),
              tooltip: 'Обновить',
            ),
          ]),
        ),

        Expanded(
          child: provider.isOrdersLoading
              ? const Center(
                  child: CircularProgressIndicator(
                      color: Color(0xFFE91E8C)))
              : orders.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('📋',
                              style: TextStyle(fontSize: 48)),
                          const SizedBox(height: 12),
                          Text('Заказов пока нет',
                              style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: const Color(0xFF9CA3AF))),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      color: const Color(0xFFE91E8C),
                      onRefresh: provider.loadOrders,
                      child: ListView.separated(
                        padding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 80),
                        itemCount: orders.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (_, i) => _OrderCard(
                          order: orders[i],
                          onChangeStatus: () => _changeStatus(
                              context, provider, orders[i]),
                          onDelete: () => _confirmDelete(
                              context, provider, orders[i]),
                        ),
                      ),
                    ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onChangeStatus;
  final VoidCallback onDelete;

  const _OrderCard({
    required this.order,
    required this.onChangeStatus,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        children: [
          // Шапка карточки
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Text('Заказ #${order.id}',
                            style: GoogleFonts.spaceGrotesk(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1C1E21))),
                        const SizedBox(width: 8),
                        OrderStatusBadge(status: order.status),
                      ]),
                      const SizedBox(height: 3),
                      Text(order.dateLabel,
                          style: GoogleFonts.inter(
                              fontSize: 12,
                              color: const Color(0xFF9CA3AF))),
                    ]),
              ),
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'status') onChangeStatus();
                  if (v == 'delete') onDelete();
                },
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                icon: const Icon(Icons.more_vert_rounded,
                    color: Color(0xFF9CA3AF)),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'status',
                    child: Row(children: [
                      const Icon(Icons.swap_horiz_rounded,
                          size: 18, color: Color(0xFF374151)),
                      const SizedBox(width: 10),
                      Text('Изменить статус',
                          style: GoogleFonts.inter(fontSize: 14)),
                    ]),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(children: [
                      const Icon(Icons.delete_outline_rounded,
                          size: 18, color: Color(0xFFEA4335)),
                      const SizedBox(width: 10),
                      Text('Удалить заказ',
                          style: GoogleFonts.inter(
                              fontSize: 14,
                              color: const Color(0xFFEA4335))),
                    ]),
                  ),
                ],
              ),
            ]),
          ),

          const Divider(height: 1, color: Color(0xFFF3F4F6)),

          // Клиент
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoRow(
                      icon: Icons.person_outline_rounded,
                      text: order.customerName),
                  const SizedBox(height: 4),
                  _InfoRow(
                      icon: Icons.phone_outlined,
                      text: order.customerPhone),
                  const SizedBox(height: 4),
                  _InfoRow(
                      icon: Icons.location_on_outlined,
                      text: order.address),
                  if (order.note != null && order.note!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    _InfoRow(
                        icon: Icons.note_outlined,
                        text: order.note!),
                  ],
                ]),
          ),

          const Divider(height: 1, color: Color(0xFFF3F4F6)),

          // Товары
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Column(
              children: order.items.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(children: [
                      Expanded(
                        child: Text(item.productName,
                            style: GoogleFonts.inter(
                                fontSize: 13,
                                color: const Color(0xFF374151)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                      Text(
                        '${item.quantity} × ${item.price.toStringAsFixed(0)} с',
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            color: const Color(0xFF9CA3AF)),
                      ),
                    ]),
                  )).toList(),
            ),
          ),

          const Divider(height: 1, color: Color(0xFFF3F4F6)),

          // Итог
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Итого:',
                      style: GoogleFonts.inter(
                          fontSize: 13,
                          color: const Color(0xFF6B7280))),
                  Text(order.totalLabel,
                      style: GoogleFonts.spaceGrotesk(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFE91E8C))),
                ]),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, size: 14, color: const Color(0xFF9CA3AF)),
      const SizedBox(width: 6),
      Expanded(
        child: Text(text,
            style: GoogleFonts.inter(
                fontSize: 13, color: const Color(0xFF374151)),
            maxLines: 2,
            overflow: TextOverflow.ellipsis),
      ),
    ]);
  }
}
