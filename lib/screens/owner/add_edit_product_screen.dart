import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../../services/product_service.dart';
import '../../widgets/app_theme.dart';

class AddEditProductSheet extends StatefulWidget {
  final ProductModel? product;
  final ProductService svc;

  const AddEditProductSheet({
    super.key,
    this.product,
    required this.svc,
  });

  @override
  State<AddEditProductSheet> createState() => _AddEditProductSheetState();
}

class _AddEditProductSheetState extends State<AddEditProductSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _piecesPerUnitCtrl = TextEditingController(text: '1');
  final _bulkPriceCtrl = TextEditingController();
  final _piecePriceCtrl = TextEditingController();
  final _piecesOnHandCtrl = TextEditingController(text: '0');
  final _reorderLevelCtrl = TextEditingController(text: '10');

  ProductCategory _category = ProductCategory.food;
  BulkUnit _bulkUnit = BulkUnit.kase;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final p = widget.product!;
      _nameCtrl.text = p.name;
      _category = p.category;
      _bulkUnit = p.bulkUnit;
      _piecesPerUnitCtrl.text = '${p.piecesPerUnit}';
      _bulkPriceCtrl.text = '${p.bulkPrice}';
      _piecePriceCtrl.text = '${p.piecePrice}';
      _piecesOnHandCtrl.text = '${p.piecesOnHand}';
      _reorderLevelCtrl.text = '${p.reorderLevel}';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _piecesPerUnitCtrl.dispose();
    _bulkPriceCtrl.dispose();
    _piecePriceCtrl.dispose();
    _piecesOnHandCtrl.dispose();
    _reorderLevelCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final p = ProductModel(
        id: _isEdit ? widget.product!.id : '',
        name: _nameCtrl.text.trim(),
        category: _category,
        bulkUnit: _bulkUnit,
        piecesPerUnit: int.parse(_piecesPerUnitCtrl.text),
        bulkPrice: double.parse(_bulkPriceCtrl.text),
        piecePrice: double.parse(_piecePriceCtrl.text),
        piecesOnHand: int.parse(_piecesOnHandCtrl.text),
        reserved: _isEdit ? widget.product!.reserved : 0,
        reorderLevel: int.parse(_reorderLevelCtrl.text),
      );

      if (_isEdit) {
        await widget.svc.updateProduct(p);
      } else {
        await widget.svc.addProduct(p);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 10,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.infoLight,
                      borderRadius: AppTheme.borderRadius8,
                    ),
                    child: Icon(
                      _isEdit ? Icons.edit_note_rounded : Icons.add_circle_outline_rounded,
                      color: AppTheme.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _isEdit ? 'Edit Product Details' : 'Add New Product',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.errorLight,
                    borderRadius: AppTheme.borderRadius8,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppTheme.error, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: const TextStyle(color: AppTheme.error, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Product Name',
                  prefixIcon: Icon(Icons.shopping_bag_outlined),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 12),

              
              DropdownButtonFormField<ProductCategory>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: const [
                  DropdownMenuItem(value: ProductCategory.food, child: Text('Food')),
                  DropdownMenuItem(value: ProductCategory.beverage, child: Text('Beverage')),
                ],
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 12),

              
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<BulkUnit>(
                      initialValue: _bulkUnit,
                      decoration: const InputDecoration(
                        labelText: 'Bulk Unit Type',
                      ),
                      items: const [
                        DropdownMenuItem(value: BulkUnit.kase, child: Text('Case')),
                        DropdownMenuItem(value: BulkUnit.sack, child: Text('Sack')),
                        DropdownMenuItem(value: BulkUnit.bag, child: Text('Bag')),
                        DropdownMenuItem(value: BulkUnit.box, child: Text('Box')),
                      ],
                      onChanged: (v) => setState(() => _bulkUnit = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _piecesPerUnitCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Pieces Per Unit',
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        final n = int.tryParse(v);
                        if (n == null || n <= 0) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _bulkPriceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Bulk Price (₱)',
                        prefixText: '₱ ',
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        final d = double.tryParse(v);
                        if (d == null || d < 0) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _piecePriceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Piece Price (₱)',
                        prefixText: '₱ ',
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        final d = double.tryParse(v);
                        if (d == null || d < 0) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _piecesOnHandCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Stock On Hand',
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        final n = int.tryParse(v);
                        if (n == null || n < 0) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _reorderLevelCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Reorder Level',
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        final n = int.tryParse(v);
                        if (n == null || n < 0) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Text(_isEdit ? 'Save Changes' : 'Add Product'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
