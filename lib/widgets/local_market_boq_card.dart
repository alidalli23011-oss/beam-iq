import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/boq_calculations.dart';
import '../utils/calculation_pdf.dart';
import '../utils/download_bytes.dart';

const String _storageKeyPrefix = 'beam_iq_local_market_boq_v1';

class LocalMarketBoqCard extends StatefulWidget {
  const LocalMarketBoqCard({
    super.key,
    required this.rebarTonnes,
    required this.cementTonnes,
    required this.sandM3,
    required this.gravelM3,
  });

  final double rebarTonnes;
  final double cementTonnes;
  final double sandM3;
  final double gravelM3;

  @override
  State<LocalMarketBoqCard> createState() => _LocalMarketBoqCardState();
}

class _LocalMarketBoqCardState extends State<LocalMarketBoqCard> {
  final _rebarPriceController = TextEditingController();
  final _cementPriceController = TextEditingController();
  final _sandPriceController = TextEditingController();
  final _gravelPriceController = TextEditingController();

  String _currency = 'IQD';
  bool _isExpanded = true;

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  @override
  void dispose() {
    _rebarPriceController.dispose();
    _cementPriceController.dispose();
    _sandPriceController.dispose();
    _gravelPriceController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCurrency =
        prefs.getString('${_storageKeyPrefix}_currency') ?? 'IQD';
    final rebar =
        prefs.getString('${_storageKeyPrefix}_rebar_$savedCurrency') ??
        (savedCurrency == 'IQD' ? '1150000' : '780');
    final cement =
        prefs.getString('${_storageKeyPrefix}_cement_$savedCurrency') ??
        (savedCurrency == 'IQD' ? '140000' : '95');
    final sand =
        prefs.getString('${_storageKeyPrefix}_sand_$savedCurrency') ??
        (savedCurrency == 'IQD' ? '20000' : '15');
    final gravel =
        prefs.getString('${_storageKeyPrefix}_gravel_$savedCurrency') ??
        (savedCurrency == 'IQD' ? '20000' : '15');

    if (mounted) {
      setState(() {
        _currency = savedCurrency;
        _rebarPriceController.text = rebar;
        _cementPriceController.text = cement;
        _sandPriceController.text = sand;
        _gravelPriceController.text = gravel;
      });
    }
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('${_storageKeyPrefix}_currency', _currency);
    await prefs.setString(
      '${_storageKeyPrefix}_rebar_$_currency',
      _rebarPriceController.text,
    );
    await prefs.setString(
      '${_storageKeyPrefix}_cement_$_currency',
      _cementPriceController.text,
    );
    await prefs.setString(
      '${_storageKeyPrefix}_sand_$_currency',
      _sandPriceController.text,
    );
    await prefs.setString(
      '${_storageKeyPrefix}_gravel_$_currency',
      _gravelPriceController.text,
    );
  }

  Future<void> _onCurrencyChanged(String newCurrency) async {
    if (newCurrency == _currency) return;
    await _saveData();
    final prefs = await SharedPreferences.getInstance();
    final rebar =
        prefs.getString('${_storageKeyPrefix}_rebar_$newCurrency') ??
        (newCurrency == 'IQD' ? '1150000' : '780');
    final cement =
        prefs.getString('${_storageKeyPrefix}_cement_$newCurrency') ??
        (newCurrency == 'IQD' ? '140000' : '95');
    final sand =
        prefs.getString('${_storageKeyPrefix}_sand_$newCurrency') ??
        (newCurrency == 'IQD' ? '20000' : '15');
    final gravel =
        prefs.getString('${_storageKeyPrefix}_gravel_$newCurrency') ??
        (newCurrency == 'IQD' ? '20000' : '15');

    setState(() {
      _currency = newCurrency;
      _rebarPriceController.text = rebar;
      _cementPriceController.text = cement;
      _sandPriceController.text = sand;
      _gravelPriceController.text = gravel;
    });
    await prefs.setString('${_storageKeyPrefix}_currency', newCurrency);
  }

  double _num(TextEditingController controller) {
    final val = double.tryParse(controller.text) ?? 0;
    return val.isFinite && val > 0 ? val : 0;
  }

  double get _rebarSubtotal =>
      widget.rebarTonnes * _num(_rebarPriceController);
  double get _cementSubtotal =>
      widget.cementTonnes * _num(_cementPriceController);
  double get _sandSubtotal => widget.sandM3 * _num(_sandPriceController);
  double get _gravelSubtotal => widget.gravelM3 * _num(_gravelPriceController);
  double get _grandTotal =>
      _rebarSubtotal + _cementSubtotal + _sandSubtotal + _gravelSubtotal;

  String _text(String ar, String en) => context.beamText(ar, en);

  @override
  Widget build(BuildContext context) {
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: LabSectionTitle(
                      title: _text(
                        'تسعير السوق المحلي العراقي (BOQ)',
                        'Local Iraqi Market Pricing (BOQ)',
                      ),
                      icon: Icons.price_change_outlined,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _isExpanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                    ),
                    onPressed:
                        () => setState(() => _isExpanded = !_isExpanded),
                    tooltip: _text('تبديل العرض', 'Toggle view'),
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  _text('عملة التسعير:', 'Pricing Currency:'),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: LabColors.muted,
                  ),
                ),
                const SizedBox(width: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'IQD',
                      label: Text('IQD (د.ع)'),
                    ),
                    ButtonSegment(
                      value: 'USD',
                      label: Text('USD (\$)'),
                    ),
                  ],
                  selected: {_currency},
                  onSelectionChanged: (selected) {
                    if (selected.isNotEmpty) {
                      _onCurrencyChanged(selected.first);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              _text(
                'أسعار المواد في السوق المحلي (تُحفظ تلقائياً):',
                'Local market material unit prices (auto-saved):',
              ),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                _priceField(
                  controller: _rebarPriceController,
                  label: _text('حديد التسليح (طن)', 'Rebar (Ton)'),
                  unit: _currency == 'IQD' ? 'IQD/t' : '\$/t',
                  key: const ValueKey('local-boq-price-rebar'),
                ),
                _priceField(
                  controller: _cementPriceController,
                  label: _text('السمنت (طن)', 'Cement (Ton)'),
                  unit: _currency == 'IQD' ? 'IQD/t' : '\$/t',
                  key: const ValueKey('local-boq-price-cement'),
                ),
                _priceField(
                  controller: _sandPriceController,
                  label: _text('الرمل (م³)', 'Sand (m³)'),
                  unit: _currency == 'IQD' ? 'IQD/m³' : '\$/m³',
                  key: const ValueKey('local-boq-price-sand'),
                ),
                _priceField(
                  controller: _gravelPriceController,
                  label: _text('الحصى (م³)', 'Gravel (m³)'),
                  unit: _currency == 'IQD' ? 'IQD/m³' : '\$/m³',
                  key: const ValueKey('local-boq-price-gravel'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LabSectionTitle(
              title: _text('جدول خلاصة الكميات والتسعير', 'BOQ Summary Table'),
              icon: Icons.table_chart_outlined,
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 16,
                columns: [
                  DataColumn(label: Text(_text('البند', 'Item'))),
                  DataColumn(label: Text(_text('الكمية', 'Quantity'))),
                  DataColumn(label: Text(_text('الوحدة', 'Unit'))),
                  DataColumn(label: Text(_text('سعر الوحدة', 'Unit Price'))),
                  DataColumn(label: Text(_text('الكلفة الجزئية', 'Subtotal'))),
                ],
                rows: [
                  _boqDataRow(
                    label: _text('حديد التسليح', 'Reinforcement Steel'),
                    quantity: widget.rebarTonnes,
                    unit: _text('طن', 'Ton'),
                    price: _num(_rebarPriceController),
                    subtotal: _rebarSubtotal,
                  ),
                  _boqDataRow(
                    label: _text('السمنت', 'Cement'),
                    quantity: widget.cementTonnes,
                    unit: _text('طن', 'Ton'),
                    price: _num(_cementPriceController),
                    subtotal: _cementSubtotal,
                  ),
                  _boqDataRow(
                    label: _text('الرمل', 'Sand'),
                    quantity: widget.sandM3,
                    unit: 'm³',
                    price: _num(_sandPriceController),
                    subtotal: _sandSubtotal,
                  ),
                  _boqDataRow(
                    label: _text('الحصى', 'Gravel'),
                    quantity: widget.gravelM3,
                    unit: 'm³',
                    price: _num(_gravelPriceController),
                    subtotal: _gravelSubtotal,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: LabColors.selectedBlue,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: LabColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _text(
                        'الكلفة الإجمالية للمواد (BOQ)',
                        'Grand Total Cost (BOQ)',
                      ),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  LtrText(
                    '${_grandTotal.toStringAsFixed(2)} $_currency',
                    style: TextStyle(
                      color: LabColors.teal,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _exportPdf,
                  icon: const Icon(Icons.picture_as_pdf_rounded),
                  label: Text(_text('تصدير تقرير PDF', 'Export PDF Report')),
                ),
                OutlinedButton.icon(
                  onPressed: _exportCsv,
                  icon: const Icon(Icons.table_view_rounded),
                  label: Text(
                    _text('تصدير Excel (.csv)', 'Export Excel (.csv)'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  DataRow _boqDataRow({
    required String label,
    required double quantity,
    required String unit,
    required double price,
    required double subtotal,
  }) {
    return DataRow(
      cells: [
        DataCell(Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
        DataCell(LtrText(quantity.toStringAsFixed(2))),
        DataCell(Text(unit)),
        DataCell(LtrText(price.toStringAsFixed(2))),
        DataCell(
          LtrText(
            '${subtotal.toStringAsFixed(2)} $_currency',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: LabColors.teal,
            ),
          ),
        ),
      ],
    );
  }

  Widget _priceField({
    required TextEditingController controller,
    required String label,
    required String unit,
    required Key key,
  }) {
    return SizedBox(
      width: 170,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: TextField(
          key: key,
          controller: controller,
          onChanged: (_) {
            setState(() {});
            _saveData();
          },
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
          ],
          decoration: InputDecoration(
            labelText: label,
            suffixText: unit,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _exportPdf() async {
    await exportCalculationPdf(
      title: _text(
        'تسعير مواد الخرسانة - السوق المحلي العراقي',
        'Local Iraqi Market Material BOQ Report',
      ),
      inputs: [
        '${_text('عملة التسعير', 'Currency')}: $_currency',
        '${_text('سعر حديد التسليح', 'Rebar price')}: ${_num(_rebarPriceController).toStringAsFixed(2)} $_currency/ton',
        '${_text('سعر السمنت', 'Cement price')}: ${_num(_cementPriceController).toStringAsFixed(2)} $_currency/ton',
        '${_text('سعر الرمل', 'Sand price')}: ${_num(_sandPriceController).toStringAsFixed(2)} $_currency/m3',
        '${_text('سعر الحصى', 'Gravel price')}: ${_num(_gravelPriceController).toStringAsFixed(2)} $_currency/m3',
      ],
      steps: [
        'Rebar subtotal = ${widget.rebarTonnes.toStringAsFixed(2)} ton × ${_num(_rebarPriceController).toStringAsFixed(2)}',
        'Cement subtotal = ${widget.cementTonnes.toStringAsFixed(2)} ton × ${_num(_cementPriceController).toStringAsFixed(2)}',
        'Sand subtotal = ${widget.sandM3.toStringAsFixed(2)} m3 × ${_num(_sandPriceController).toStringAsFixed(2)}',
        'Gravel subtotal = ${widget.gravelM3.toStringAsFixed(2)} m3 × ${_num(_gravelPriceController).toStringAsFixed(2)}',
        'Grand total = sum of material subtotals',
      ],
      results: [
        '${_text('حديد التسليح', 'Rebar')}: ${widget.rebarTonnes.toStringAsFixed(2)} ton · ${_rebarSubtotal.toStringAsFixed(2)} $_currency',
        '${_text('السمنت', 'Cement')}: ${widget.cementTonnes.toStringAsFixed(2)} ton · ${_cementSubtotal.toStringAsFixed(2)} $_currency',
        '${_text('الرمل', 'Sand')}: ${widget.sandM3.toStringAsFixed(2)} m3 · ${_sandSubtotal.toStringAsFixed(2)} $_currency',
        '${_text('الحصى', 'Gravel')}: ${widget.gravelM3.toStringAsFixed(2)} m3 · ${_gravelSubtotal.toStringAsFixed(2)} $_currency',
        '${_text('الكلفة الإجمالية', 'Grand Total')}: ${_grandTotal.toStringAsFixed(2)} $_currency',
      ],
      isArabic: context.isBeamArabic,
    );
  }

  Future<void> _exportCsv() async {
    final rows = <List<String>>[
      [
        _text('البند', 'Item'),
        _text('الكمية', 'Quantity'),
        _text('الوحدة', 'Unit'),
        _text('سعر الوحدة', 'Unit Price'),
        _text('الكلفة الجزئية', 'Subtotal'),
        _text('العملة', 'Currency'),
      ],
      [
        _text('حديد التسليح', 'Reinforcement Steel'),
        widget.rebarTonnes.toStringAsFixed(2),
        _text('طن', 'Ton'),
        _num(_rebarPriceController).toStringAsFixed(2),
        _rebarSubtotal.toStringAsFixed(2),
        _currency,
      ],
      [
        _text('السمنت', 'Cement'),
        widget.cementTonnes.toStringAsFixed(2),
        _text('طن', 'Ton'),
        _num(_cementPriceController).toStringAsFixed(2),
        _cementSubtotal.toStringAsFixed(2),
        _currency,
      ],
      [
        _text('الرمل', 'Sand'),
        widget.sandM3.toStringAsFixed(2),
        'm³',
        _num(_sandPriceController).toStringAsFixed(2),
        _sandSubtotal.toStringAsFixed(2),
        _currency,
      ],
      [
        _text('الحصى', 'Gravel'),
        widget.gravelM3.toStringAsFixed(2),
        'm³',
        _num(_gravelPriceController).toStringAsFixed(2),
        _gravelSubtotal.toStringAsFixed(2),
        _currency,
      ],
      [
        _text('الكلفة الإجمالية للمواد', 'Grand Total Cost'),
        '',
        '',
        '',
        _grandTotal.toStringAsFixed(2),
        _currency,
      ],
    ];
    await downloadBytesFile(
      'beam_local_market_boq.csv',
      encodeBoqCsv(rows),
      'text/csv;charset=utf-8',
    );
  }
}
