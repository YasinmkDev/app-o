import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:image_picker/image_picker.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/repositories/zone_repository.dart';
import 'package:resturantpos/widgets/reusable_input.dart';
import 'package:uuid/uuid.dart';

/// Preset colors for zone background (value stored as int for API).
final List<Color> _presetZoneColors = [
  const Color(0xFF000000),
  const Color(0xFFF44336),
  const Color(0xFFE91E63),
  const Color(0xFF9C27B0),
  const Color(0xFF673AB7),
  const Color(0xFF3F51B5),
  const Color(0xFF2196F3),
  const Color(0xFF03A9F4),
  const Color(0xFF00BCD4),
  const Color(0xFF009688),
  const Color(0xFF4CAF50),
  const Color(0xFF8BC34A),
  const Color(0xFFCDDC39),
  const Color(0xFFFFEB3B),
  const Color(0xFFFFC107),
  const Color(0xFFFF9800),
  const Color(0xFFFF5722),
  const Color(0xFF795548),
  const Color(0xFF9E9E9E),
  const Color(0xFFFFFFFF),
];

class AddOrEditZonePage extends StatefulWidget {
  final Map<String, dynamic>? zone;

  const AddOrEditZonePage({Key? key, this.zone}) : super(key: key);

  @override
  State<AddOrEditZonePage> createState() => _AddOrEditZonePageState();
}

class _AddOrEditZonePageState extends State<AddOrEditZonePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _zoneNumberController = TextEditingController();
  final _numberPositionsController = TextEditingController();
  bool _isActive = true;
  bool _isLoading = false;
  /// Background color as Flutter Color.value (ARGB as int).
  /// Stored internally as int; serialized to API as hex string.
  int _selectedBackgroundColor = 0;
  /// Zone image as base64 string (from image picker or API).
  String? _imageDataBase64;
  final ZoneRepository _zoneRepo = ZoneRepository();

  bool get isEditMode => widget.zone != null && widget.zone!.isNotEmpty;

  int _parseBackgroundColor(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;

    final raw = v.toString().trim();
    if (raw.isEmpty) return 0;

    // Format: "R,G,B" (boss suggestion).
    if (raw.contains(',') && raw.split(',').length >= 3) {
      final parts = raw.split(',').map((e) => e.trim()).toList();
      if (parts.length >= 3) {
        final r = int.tryParse(parts[0]) ?? 0;
        final g = int.tryParse(parts[1]) ?? 0;
        final b = int.tryParse(parts[2]) ?? 0;
        return (0xFF << 24) | ((r & 0xFF) << 16) | ((g & 0xFF) << 8) | (b & 0xFF);
      }
    }

    var s = raw;
    if (s.startsWith('#')) s = s.substring(1);
    if (s.startsWith('0x') || s.startsWith('0X')) s = s.substring(2);

    // If backend sends #RRGGBB, upgrade to #AARRGGBB (assume FF alpha).
    if (s.length == 6) s = 'FF$s';

    if (s.length == 8) {
      return int.tryParse(s, radix: 16) ?? 0;
    }

    // Fallback: if backend still sends decimal (legacy behavior).
    return int.tryParse(raw) ?? 0;
  }

  String _backgroundColorToApiString(int colorValue) {
    // Convert ARGB int (0xAARRGGBB) to "R,G,B"
    final r = (colorValue >> 16) & 0xFF;
    final g = (colorValue >> 8) & 0xFF;
    final b = colorValue & 0xFF;
    return '$r,$g,$b';
  }

  @override
  void initState() {
    super.initState();
    if (isEditMode) _populateFields();
  }

  void _populateFields() {
    final z = widget.zone!;
    String str(dynamic v) => v == null ? '' : v.toString();
    _nameController.text =
        str(z['positionZoneName'] ?? z['position_zone_name']);
    _descriptionController.text = str(z['description']);
    _zoneNumberController.text =
        str(z['positionZoneNumber'] ?? z['position_zone_number']);
    _numberPositionsController.text =
        str(z['numberPositionsOnZone'] ?? z['number_positions_on_zone']);
    final bg = z['backgroundColor'] ?? z['background_color'];
    _selectedBackgroundColor = _parseBackgroundColor(bg);
    final img = z['imageData'] ?? z['image_data'];
    if (img != null && img.toString().isNotEmpty) {
      _imageDataBase64 = img.toString();
    }
    _isActive = z['isActive'] == true || z['is_active'] == true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _zoneNumberController.dispose();
    _numberPositionsController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );
    if (image != null) {
      final bytes = await File(image.path).readAsBytes();
      if (mounted) {
        setState(() {
          _imageDataBase64 = base64Encode(bytes);
        });
      }
    }
  }

  Map<String, dynamic> _buildPayload() {
    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    final companyIdValue =
        signedBranch?['companyId'] ?? defaultCompany?['companyId'] ?? nullId;
    final employeeIdValue = signedUser?.employeeId ?? nullId;

    return {
      'positionZoneId': isEditMode
          ? (widget.zone!['positionZoneId'] ?? widget.zone!['position_zone_id'])
              ?.toString()
          : const Uuid().v4(),
      'positionZoneName': _nameController.text.trim(),
      'positionZoneNumber':
          int.tryParse(_zoneNumberController.text.trim()) ?? 0,
      'numberPositionsOnZone':
          int.tryParse(_numberPositionsController.text.trim()) ?? 0,
      'description': _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      'branchId': branchIdValue,
      'isActive': _isActive,
      // Backend expects "R,G,B" (ex: "255,243,54") not a raw decimal int.
      'imageData': _imageDataBase64,
      'employeeId': employeeIdValue,
      'companyId': companyIdValue,
    };
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    if (branchIdValue.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocaleText('please_select_a_branch'),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final payload = _buildPayload();
      final result =
          await _zoneRepo.saveZone(payload, isUpdate: isEditMode);
      final ok = result is Map && (result['isSuccessful'] == true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LocaleText(
              ok ? 'zone_saved' : (result['message']?.toString() ?? 'error'),
            ),
            backgroundColor: ok ? kGreenColor : kRedColor,
          ),
        );
        if (ok) Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: kRedColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor:
            isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: LocaleText(
          isEditMode ? 'edit_zone' : 'add_zone',
          style: TextStyle(
            color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(20),
          children: [
            _buildSectionCard(
              titleKey: 'basic_information',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReusableInput(
                    controller: _nameController,
                    labelText: 'zone_name',
                    borderRadius: appButtonRadiusValue,
                    errorText: Locales.string(context, 'required_field'),
                  ),
                  const SizedBox(height: 16),
                  ReusableInput(
                    controller: _descriptionController,
                    labelText: 'description',
                    maxLines: 2,
                    borderRadius: appButtonRadiusValue,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ReusableInput(
                          controller: _zoneNumberController,
                          labelText: 'zone_number',
                          keyboardType: TextInputType.number,
                          borderRadius: appButtonRadiusValue,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ReusableInput(
                          controller: _numberPositionsController,
                          labelText: 'number_positions',
                          keyboardType: TextInputType.number,
                          borderRadius: appButtonRadiusValue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: LocaleText(
                      'is_active',
                      style: TextStyle(
                        color: kTextColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                    activeColor: kPrimaryColor,
                  ),
                ],
              ),
            ),
            _buildSectionCard(
              titleKey: 'appearance',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LocaleText(
                    'background_color',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: kTextColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _buildColorChip(0, null),
                      ..._presetZoneColors
                          .map((c) => _buildColorChip(c.value, c)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  LocaleText(
                    'zone_image',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: kTextColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 150,
                      decoration: BoxDecoration(
                        border: Border.all(color: kGreyColor.withValues(alpha: 0.4)),
                        borderRadius: appButtonRadius,
                        color: kGreyColor.withValues(alpha: 0.1),
                      ),
                      child: _imageDataBase64 != null &&
                              _imageDataBase64!.isNotEmpty
                          ? ClipRRect(
                              borderRadius: appButtonRadius,
                              child: Image.memory(
                                base64Decode(_imageDataBase64!),
                                fit: BoxFit.cover,
                                width: double.infinity,
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate,
                                  size: 48,
                                  color: kGreyColor.withValues(alpha: 0.5),
                                ),
                                const SizedBox(height: 8),
                                LocaleText(
                                  'tap_to_add_image',
                                  style: TextStyle(
                                    color: kGreyColor.withValues(alpha: 0.6),
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  if (_imageDataBase64 != null &&
                      _imageDataBase64!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () =>
                          setState(() => _imageDataBase64 = null),
                      icon: const Icon(Icons.delete_outline, size: 20),
                      label: const LocaleText('remove_image'),
                      style: TextButton.styleFrom(
                        foregroundColor: kRedColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: appButtonRadius,
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: kWhiteColor,
                        ),
                      )
                    : LocaleText(
                        isEditMode ? 'update' : 'save',
                        style: const TextStyle(
                          color: kWhiteColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildColorChip(int value, Color? color) {
    final isSelected = _selectedBackgroundColor == value;
    return InkWell(
      onTap: () => setState(() => _selectedBackgroundColor = value),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color ?? kGreyColor.withValues(alpha: 0.3),
          border: Border.all(
            color: isSelected ? kPrimaryColor : kTransparentColor,
            width: 3,
          ),
          boxShadow: [
            if (color != null && value != 0xFFFFFFFF)
              BoxShadow(
                color: color.withValues(alpha: 0.5),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: value == 0
            ? Icon(
                Icons.block,
                size: 20,
                color: kGreyColor.withValues(alpha: 0.6),
              )
            : null,
      ),
    );
  }

  Widget _buildSectionCard({
    required String titleKey,
    required Widget child,
  }) {
    return Card(
      margin: EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: appButtonRadius),
      elevation: 1,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: LocaleText(
                titleKey,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: kPrimaryColor,
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}
