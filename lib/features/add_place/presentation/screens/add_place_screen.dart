import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../domain/entities/new_venue.dart';
import '../providers/add_place_provider.dart';

/// صفحة إضافة مكان. للأدمن بس: غيره بيشوف رسالة إن الصفحة مش ليه،
/// وحتى لو وصل لها، Supabase بيرفض أي كتابة منه.
class AddPlaceScreen extends ConsumerWidget {
  const AddPlaceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adminState = ref.watch(isAdminProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(
          backgroundColor: AppColors.canvas,
          elevation: 0,
          scrolledUnderElevation: 0,
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
          title: const Text(
            'إضافة مكان',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: adminState.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (_, _) => const _NotAllowed(),
          data: (isAdmin) => isAdmin ? const _AddPlaceForm() : const _NotAllowed(),
        ),
      ),
    );
  }
}

class _NotAllowed extends StatelessWidget {
  const _NotAllowed();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline_rounded,
                size: 44, color: AppColors.textTertiary),
            const SizedBox(height: 14),
            const Text(
              'الصفحة دي للأدمن بس',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 18),
            CustomButton(
              text: 'رجوع',
              isOutlined: true,
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddPlaceForm extends ConsumerStatefulWidget {
  const _AddPlaceForm();

  @override
  ConsumerState<_AddPlaceForm> createState() => _AddPlaceFormState();
}

class _AddPlaceFormState extends ConsumerState<_AddPlaceForm> {
  /// نفس أنواع الأماكن اللي في الداتابيز (القيمة، الاسم).
  static const _types = [
    ('cafe', 'كافيه'),
    ('library', 'مكتبة'),
    ('workspace', 'ورك سبيس'),
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _coordsController = TextEditingController();
  final _hoursController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _type = 'cafe';
  PickedVenueImage? _image;
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _coordsController.dispose();
    _hoursController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      // المستخدم ممكن يكون رجع من المعرض على شاشة تانية، فبنفحص قبل setState.
      if (!mounted) return;

      var extension = file.name.split('.').last.toLowerCase();
      if (extension == 'jpeg') extension = 'jpg';
      if (!['jpg', 'png', 'webp'].contains(extension)) extension = 'jpg';

      setState(() {
        _image = PickedVenueImage(bytes: bytes, extension: extension);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'مقدرناش نفتح الصورة، جرّب تاني');
    }
  }

  /// بيقرا "29.9723, 30.9419" (زي ما Google Maps بينسخها) ويرجّع (lat, lng).
  (double, double)? _parseCoords(String value) {
    final parts = value
        .replaceAll('،', ',')
        .split(RegExp(r'[,\s]+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.length != 2) return null;

    final lat = double.tryParse(parts[0]);
    final lng = double.tryParse(parts[1]);
    if (lat == null || lng == null) return null;
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;
    return (lat, lng);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final coords = _parseCoords(_coordsController.text.trim())!;
    final description = _descriptionController.text.trim();
    final hours = _hoursController.text.trim();

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final result = await ref
        .read(addPlaceSubmitProvider.notifier)
        .submit(
          NewVenueDraft(
            name: _nameController.text.trim(),
            venueType: _type,
            address: _addressController.text.trim(),
            latitude: coords.$1,
            longitude: coords.$2,
            description: description.isEmpty ? null : description,
            workingHours: hours.isEmpty ? null : hours,
            image: _image,
          ),
        );

    if (!mounted) return;

    if (result == AddPlaceResult.failed) {
      setState(() {
        _isSubmitting = false;
        _error = 'مقدرناش نضيف المكان، جرّب تاني';
      });
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result == AddPlaceResult.saved
              ? 'اتضاف المكان'
              : 'اتضاف المكان بس الصورة معلقتش، ضيفها تاني',
        ),
      ),
    );
    // true = اتضاف مكان، فالشاشة اللي فتحتنا تحدّث القوايم.
    context.pop(true);
  }

  InputDecoration _decoration(String hint) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color),
        );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.textTertiary),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.all(14),
      border: border(AppColors.borderSubtle),
      enabledBorder: border(AppColors.borderSubtle),
      focusedBorder: border(AppColors.primary),
      errorBorder: border(AppColors.danger),
      focusedErrorBorder: border(AppColors.danger),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6, top: 14),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    );

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _label('اسم المكان'),
          TextFormField(
            controller: _nameController,
            style: textStyle,
            decoration: _decoration('مثلًا: ذا ديلي جرين'),
            validator: (value) {
              final text = (value ?? '').trim();
              if (text.isEmpty) return 'اكتب اسم المكان';
              if (text.length > 80) return 'الاسم طويل أوي';
              return null;
            },
          ),
          _label('النوع'),
          Wrap(
            spacing: 8,
            children: [
              for (final type in _types)
                ChoiceChip(
                  label: Text(type.$2),
                  selected: _type == type.$1,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _type == type.$1
                        ? Colors.white
                        : AppColors.textSecondary,
                  ),
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _type = type.$1),
                ),
            ],
          ),
          _label('العنوان'),
          TextFormField(
            controller: _addressController,
            style: textStyle,
            decoration: _decoration('الحي والشارع'),
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'اكتب العنوان' : null,
          ),
          _label('الإحداثيات'),
          TextFormField(
            controller: _coordsController,
            style: textStyle,
            textDirection: TextDirection.ltr,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: _decoration('29.9723, 30.9419'),
            validator: (value) => _parseCoords((value ?? '').trim()) == null
                ? 'الصق الإحداثيات زي ما Google Maps بينسخها: خط العرض، فاصلة، خط الطول'
                : null,
          ),
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'في Google Maps دوس مطوّلًا على المكان وانسخ الرقمين اللي بيظهروا فوق.',
              style: TextStyle(fontSize: 11.5, color: AppColors.textTertiary),
            ),
          ),
          _label('مواعيد العمل (اختياري)'),
          TextFormField(
            controller: _hoursController,
            style: textStyle,
            decoration: _decoration('08:00 AM - 12:00 AM'),
          ),
          _label('وصف (اختياري)'),
          TextFormField(
            controller: _descriptionController,
            style: textStyle,
            maxLines: 3,
            decoration: _decoration('كافيه هادئ للمذاكرة...'),
          ),
          _label('صورة المكان (اختياري)'),
          _ImagePickerBox(image: _image, onPick: _pickImage),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.danger,
              ),
            ),
          ],
          const SizedBox(height: 22),
          CustomButton(
            text: 'ضيف المكان',
            isLoading: _isSubmitting,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

class _ImagePickerBox extends StatelessWidget {
  final PickedVenueImage? image;
  final VoidCallback onPick;

  const _ImagePickerBox({required this.image, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onPick,
      child: Container(
        height: 160,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: image == null
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined,
                      size: 34, color: AppColors.textTertiary),
                  SizedBox(height: 8),
                  Text(
                    'اختار صورة من الجهاز',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              )
            : Image.memory(image!.bytes, fit: BoxFit.cover),
      ),
    );
  }
}