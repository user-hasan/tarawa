import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../models/farmer_form_data.dart';

/// Reusable create/edit farmer form (TAR-07).
///
/// The widget owns only text controllers; persisting is delegated to
/// [onSubmit] so the same form can be used for add and edit (and from the
/// details page later).
class FarmerForm extends StatefulWidget {
  const FarmerForm({
    super.key,
    required this.initialData,
    required this.onSubmit,
    required this.onCancel,
    this.isSaving = false,
    this.deleteAction,
  });

  final FarmerFormData initialData;
  final ValueChanged<FarmerFormData> onSubmit;
  final VoidCallback onCancel;

  /// Disables the fields and shows a spinner on the save button.
  final bool isSaving;

  /// Optional destructive action rendered next to the form buttons (edit
  /// mode only).
  final Widget? deleteAction;

  @override
  State<FarmerForm> createState() => _FarmerFormState();
}

class _FarmerFormState extends State<FarmerForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _regionController;
  late final TextEditingController _notesController;

  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    final FarmerFormData data = widget.initialData;
    _nameController = TextEditingController(text: data.name);
    _phoneController = TextEditingController(text: data.phone);
    _emailController = TextEditingController(text: data.email);
    _regionController = TextEditingController(text: data.region);
    _notesController = TextEditingController(text: data.notes ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _regionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.isSaving) {
      return;
    }
    // Show validation errors from now on, so messages appear under fields
    // instead of only blocking the save silently.
    setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
    if (_formKey.currentState?.validate() != true) {
      return;
    }
    widget.onSubmit(
      FarmerFormData(
        name: _nameController.text,
        phone: _phoneController.text,
        email: _emailController.text,
        region: _regionController.text,
        notes: _notesController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = !widget.isSaving;

    return Form(
      key: _formKey,
      autovalidateMode: _autovalidateMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool isWide = constraints.maxWidth >= 640;

              final Widget nameField = _nameField(enabled);
              final Widget phoneField = _phoneField(enabled);
              final Widget emailField = _emailField(enabled);
              final Widget regionField = _regionField(enabled);

              if (!isWide) {
                return Column(
                  children: <Widget>[
                    nameField,
                    const SizedBox(height: AppSpacing.md),
                    phoneField,
                    const SizedBox(height: AppSpacing.md),
                    emailField,
                    const SizedBox(height: AppSpacing.md),
                    regionField,
                  ],
                );
              }

              return Column(
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(child: nameField),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: phoneField),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(child: emailField),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: regionField),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          _notesField(enabled),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              if (widget.deleteAction != null) widget.deleteAction!,
              AppButton(
                label: 'إلغاء',
                variant: AppButtonVariant.outlined,
                onPressed: widget.isSaving ? null : widget.onCancel,
              ),
              AppButton(
                label: 'حفظ',
                icon: Icons.save_outlined,
                isLoading: widget.isSaving,
                onPressed: enabled ? _submit : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _nameField(bool enabled) {
    return AppTextField(
      controller: _nameController,
      label: 'الاسم الكامل',
      hint: 'مثال: أحمد الحداد',
      prefixIcon: Icons.person_outline,
      enabled: enabled,
      textInputAction: TextInputAction.next,
      autofillHints: const <String>[AutofillHints.name],
      validator: FarmerFormData.validateName,
    );
  }

  Widget _phoneField(bool enabled) {
    return AppTextField(
      controller: _phoneController,
      label: 'رقم الهاتف',
      hint: '+967771000000',
      prefixIcon: Icons.phone_outlined,
      enabled: enabled,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      autofillHints: const <String>[AutofillHints.telephoneNumber],
      validator: FarmerFormData.validatePhone,
    );
  }

  Widget _emailField(bool enabled) {
    return AppTextField(
      controller: _emailController,
      label: 'البريد الإلكتروني',
      hint: 'name@tarawa.example',
      prefixIcon: Icons.mail_outline,
      enabled: enabled,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const <String>[AutofillHints.email],
      validator: FarmerFormData.validateEmail,
    );
  }

  Widget _regionField(bool enabled) {
    return AppTextField(
      controller: _regionController,
      label: 'المنطقة',
      hint: 'مثال: إب',
      prefixIcon: Icons.location_on_outlined,
      enabled: enabled,
      textInputAction: TextInputAction.next,
      autofillHints: const <String>[AutofillHints.addressCity],
      validator: FarmerFormData.validateRegion,
    );
  }

  Widget _notesField(bool enabled) {
    return AppTextField(
      controller: _notesController,
      label: 'ملاحظات (اختياري)',
      hint: 'أي معلومات إضافية عن المزارع',
      prefixIcon: Icons.notes_outlined,
      enabled: enabled,
      minLines: 3,
      maxLines: 3,
      textInputAction: TextInputAction.newline,
      validator: FarmerFormData.validateNotes,
    );
  }
}
