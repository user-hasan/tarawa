import 'farmer.dart';

/// Editable farmer fields used by the create/edit form (TAR-07).
///
/// The form is intentionally immutable: the widget owns the controllers and
/// builds a new [FarmerFormData] on submit, so nothing is written to
/// [AppStore] until the user explicitly saves.
class FarmerFormData {
  const FarmerFormData({
    required this.name,
    required this.phone,
    required this.email,
    required this.region,
    this.notes,
  });

  factory FarmerFormData.fromFarmer(Farmer farmer) {
    return FarmerFormData(
      name: farmer.name,
      phone: farmer.phone,
      email: farmer.email,
      region: farmer.region,
      notes: farmer.notes,
    );
  }

  final String name;
  final String phone;
  final String email;
  final String region;
  final String? notes;

  /// True when every required field would pass [validate].
  bool get isValid =>
      validateName(name) == null &&
      validatePhone(phone) == null &&
      validateEmail(email) == null &&
      validateRegion(region) == null &&
      validateNotes(notes) == null;

  /// Runs all validators, returning the first error message (if any).
  String? validate() =>
      validateName(name) ??
      validatePhone(phone) ??
      validateEmail(email) ??
      validateRegion(region) ??
      validateNotes(notes);

  static String? validateName(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'الاسم مطلوب';
    }
    if (text.length < 3) {
      return 'الاسم يجب أن يكون 3 أحرف على الأقل';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'رقم الهاتف مطلوب';
    }
    // Accept an optional leading `+` followed by 7–15 digits.
    if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(text)) {
      return 'أدخل رقم هاتف صحيحًا (7–15 رقمًا)';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'البريد الإلكتروني مطلوب';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
      return 'أدخل بريدًا إلكترونيًا صحيحًا';
    }
    return null;
  }

  static String? validateRegion(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'المنطقة مطلوبة';
    }
    return null;
  }

  static String? validateNotes(String? value) {
    final String text = value?.trim() ?? '';
    if (text.length > 300) {
      return 'الملاحظات يجب ألا تتجاوز 300 حرف';
    }
    return null;
  }

  /// Returns a copy with surrounding whitespace removed and empty notes as
  /// `null`, matching the [Farmer] contract.
  FarmerFormData normalized() {
    final String? notesText = notes?.trim();
    return FarmerFormData(
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
      region: region.trim(),
      notes: (notesText == null || notesText.isEmpty) ? null : notesText,
    );
  }

  /// Builds the persisted model while keeping the original id and join date
  /// when editing.
  Farmer toFarmer({required String id, required DateTime joinedAt}) {
    final FarmerFormData clean = normalized();
    return Farmer(
      id: id,
      name: clean.name,
      phone: clean.phone,
      email: clean.email,
      region: clean.region,
      joinedAt: joinedAt,
      notes: clean.notes,
    );
  }
}
