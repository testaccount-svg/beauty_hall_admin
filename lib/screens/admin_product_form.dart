// lib/screens/admin/admin_product_form.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/admin_provider.dart';
import '../../models/product_model.dart';

class AdminProductForm extends StatefulWidget {
  final ProductModel? product; // null = добавить, не null = редактировать
  const AdminProductForm({super.key, this.product});
  @override
  State<AdminProductForm> createState() => _AdminProductFormState();
}

class _AdminProductFormState extends State<AdminProductForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _imageCtrl;
  late final TextEditingController _stockCtrl;
  late String _category;
  late bool _available;

  bool get _isEdit => widget.product != null;

  static const _categories = [
    {'value': 'skin',  'label': 'Уход за кожей'},
    {'value': 'lips',  'label': 'Губы'},
    {'value': 'eyes',  'label': 'Глаза'},
    {'value': 'hair',  'label': 'Волосы'},
    {'value': 'nails', 'label': 'Ногти'},
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _priceCtrl = TextEditingController(
        text: p != null ? p.price.toStringAsFixed(0) : '');
    _imageCtrl = TextEditingController(text: p?.imageUrl ?? '');
    _stockCtrl = TextEditingController(
        text: p != null ? '${p.stock}' : '');
    _category = p?.category ?? 'skin';
    _available = p?.isAvailable ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _imageCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<AdminProvider>();

    final data = {
      'name': _nameCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'price': double.tryParse(_priceCtrl.text.trim()) ?? 0,
      'imageUrl': _imageCtrl.text.trim(),
      'category': _category,
      'stock': int.tryParse(_stockCtrl.text.trim()) ?? 0,
      'isAvailable': _available,
      'createdAt': widget.product?.createdAt ?? DateTime.now().toIso8601String(),
    };

    bool ok;
    if (_isEdit) {
      ok = await provider.editProduct(widget.product!.id!, data);
    } else {
      ok = await provider.addProduct(ProductModel.fromJson(data));
    }

    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isEdit ? 'Товар обновлён' : 'Товар добавлен'),
        backgroundColor: const Color(0xFF34A853),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AdminProvider>().isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF1C1E21), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_isEdit ? 'Редактировать товар' : 'Новый товар',
            style: GoogleFonts.spaceGrotesk(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1C1E21))),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _Label('ОСНОВНАЯ ИНФОРМАЦИЯ'),
            const SizedBox(height: 10),
            _Card(children: [
              _Field(ctrl: _nameCtrl, label: 'Название товара',
                  icon: Icons.inventory_2_outlined),
              const _Div(),
              _Field(ctrl: _descCtrl, label: 'Описание',
                  icon: Icons.notes_rounded, maxLines: 3),
            ]),

            const SizedBox(height: 20),

            _Label('ЦЕНА И НАЛИЧИЕ'),
            const SizedBox(height: 10),
            _Card(children: [
              _Field(
                ctrl: _priceCtrl,
                label: 'Цена (с)',
                icon: Icons.payments_outlined,
                keyboardType: TextInputType.number,
                hint: '1500',
              ),
              const _Div(),
              _Field(
                ctrl: _stockCtrl,
                label: 'Количество на складе',
                icon: Icons.warehouse_outlined,
                keyboardType: TextInputType.number,
                hint: '50',
              ),
              const _Div(),
              // Переключатель наличия
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  const Icon(Icons.check_circle_outline_rounded,
                      color: Color(0xFF9CA3AF), size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Доступен для покупки',
                        style: GoogleFonts.inter(
                            fontSize: 14,
                            color: const Color(0xFF374151))),
                  ),
                  Switch(
                    value: _available,
                    onChanged: (v) => setState(() => _available = v),
                    activeColor: const Color(0xFFE91E8C),
                  ),
                ]),
              ),
            ]),

            const SizedBox(height: 20),

            _Label('КАТЕГОРИЯ'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((c) {
                final sel = _category == c['value'];
                return GestureDetector(
                  onTap: () => setState(() => _category = c['value']!),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: sel
                          ? const Color(0xFFE91E8C)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: sel
                              ? const Color(0xFFE91E8C)
                              : const Color(0xFFE5E7EB)),
                    ),
                    child: Text(c['label']!,
                        style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: sel
                                ? Colors.white
                                : const Color(0xFF374151))),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            _Label('ФОТО'),
            const SizedBox(height: 10),
            _Card(children: [
              _Field(
                ctrl: _imageCtrl,
                label: 'URL изображения',
                icon: Icons.image_outlined,
                hint: 'https://example.com/image.jpg',
                required: false,
              ),
            ]),

            // Превью
            if (_imageCtrl.text.isNotEmpty) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 160,
                  width: double.infinity,
                  child: Image.network(
                    _imageCtrl.text,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFFFFF0F7),
                      child: const Center(
                        child: Icon(Icons.broken_image_outlined,
                            color: Color(0xFFE91E8C), size: 32),
                      ),
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: loading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE91E8C),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5))
                    : Text(_isEdit ? 'Сохранить изменения' : 'Добавить товар',
                        style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF9CA3AF),
          letterSpacing: 1.0));
}

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});
  @override
  Widget build(BuildContext context) => Container(
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(children: children));
}

class _Div extends StatelessWidget {
  const _Div();
  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, color: Color(0xFFF3F4F6));
}

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final String? hint;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool required;

  const _Field({
    required this.ctrl,
    required this.label,
    required this.icon,
    this.hint,
    this.keyboardType,
    this.maxLines = 1,
    this.required = true,
  });

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: ctrl,
        keyboardType: keyboardType,
        maxLines: maxLines,
        onChanged: (_) {},
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          hintStyle: GoogleFonts.inter(
              color: const Color(0xFFD1D5DB), fontSize: 13),
          labelStyle: GoogleFonts.inter(
              color: const Color(0xFF9CA3AF), fontSize: 13),
          prefixIcon: Icon(icon, color: const Color(0xFF9CA3AF), size: 20),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
        ),
        style: GoogleFonts.inter(
            fontSize: 14, color: const Color(0xFF1C1E21)),
        validator: required
            ? (v) => v?.trim().isEmpty == true ? 'Обязательное поле' : null
            : null,
      );
}
