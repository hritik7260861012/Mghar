import 'dart:typed_data';

import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/status_l10n.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/property_validator.dart';
import '../../core/utils/validator_errors.dart';
import '../../data/models/property.dart';
import '../../shared/layout/dashboard_scaffold.dart';
import '../../shared/widgets/mg_button.dart';
import '../../shared/widgets/mg_dropdown.dart';
import '../../shared/widgets/mg_feedback.dart';
import '../../shared/widgets/mg_page_body.dart';
import '../../shared/widgets/mg_state_views.dart';
import '../../shared/widgets/mg_text_field.dart';

class _PendingImage {
  const _PendingImage({required this.bytes, required this.mimeType});

  final Uint8List bytes;
  final String mimeType;
}

/// Owner listing form. Talks only to [PropertyRepository] and
/// [MediaStorageService]; server-managed fields never leave this screen.
class OwnerPropertyFormScreen extends StatefulWidget {
  const OwnerPropertyFormScreen({
    super.key,
    this.propertyId,
    this.initialProperty,
  });

  final String? propertyId;
  final Property? initialProperty;

  @override
  State<OwnerPropertyFormScreen> createState() =>
      _OwnerPropertyFormScreenState();
}

class _OwnerPropertyFormScreenState extends State<OwnerPropertyFormScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _locality = TextEditingController();
  final _addressLine = TextEditingController();
  final _landmark = TextEditingController();
  final _pinCode = TextEditingController();
  final _monthlyRent = TextEditingController();
  final _deposit = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();

  PropertyCategory _category = PropertyCategory.room;
  FurnishingStatus _furnishing = FurnishingStatus.unfurnished;
  DateTime? _availableFrom;
  final List<String> _imageUrls = <String>[];
  final List<_PendingImage> _pendingImages = <_PendingImage>[];
  Map<PropertyFormField, FieldValidationError> _errors =
      <PropertyFormField, FieldValidationError>{};

  String? _propertyId;
  bool _initialized = false;
  bool _loading = false;
  bool _loadFailed = false;
  bool _busy = false;
  bool _readOnly = false;

  bool get _isEditing => widget.propertyId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _propertyId = widget.propertyId;
    final initial = widget.initialProperty;
    if (initial != null) {
      _applyProperty(initial);
      return;
    }
    if (widget.propertyId != null) {
      _loadProperty(widget.propertyId!);
    }
  }

  Future<void> _loadProperty(String id) async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final property = await context.deps.propertyRepository.getById(id);
      if (!mounted) return;
      if (property == null) {
        setState(() {
          _loading = false;
          _loadFailed = true;
        });
        return;
      }
      setState(() {
        _applyProperty(property);
        _loading = false;
      });
    } on AppException {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  void _applyProperty(Property property) {
    _title.text = property.title;
    _description.text = property.description;
    _city.text = property.city;
    _state.text = property.state;
    _locality.text = property.locality;
    _addressLine.text = property.addressLine ?? '';
    _landmark.text = property.landmark ?? '';
    _pinCode.text = property.pinCode ?? '';
    _monthlyRent.text = property.monthlyRent > 0
        ? property.monthlyRent.toString()
        : '';
    _deposit.text = property.deposit > 0 ? property.deposit.toString() : '';
    _latitude.text = property.latitude?.toString() ?? '';
    _longitude.text = property.longitude?.toString() ?? '';
    _category = property.category;
    _furnishing = property.furnishing;
    _availableFrom = property.availableFrom;
    _imageUrls
      ..clear()
      ..addAll(property.imageUrls);
    _readOnly = property.status == PropertyStatus.pendingApproval;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _city.dispose();
    _state.dispose();
    _locality.dispose();
    _addressLine.dispose();
    _landmark.dispose();
    _pinCode.dispose();
    _monthlyRent.dispose();
    _deposit.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return DashboardScaffold(
      title: _isEditing
          ? l10n.propertyFormEditTitle
          : l10n.propertyFormAddTitle,
      subtitle: l10n.propertyFormSubtitle,
      currentPath: AppRoutes.ownerProperties,
      navigation: DashboardNavigation.owner(l10n),
      child: _loading
          ? const SizedBox(height: 320, child: MgLoadingView())
          : _loadFailed
          ? MgErrorView(
              error: null,
              title: l10n.somethingWentWrong,
              onRetry: () {
                final id = widget.propertyId;
                if (id != null) _loadProperty(id);
              },
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (_readOnly)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: MgComingSoonPanel(
                      title: l10n.propertyStatusPending,
                      body: l10n.propertyUnderReviewNotice,
                      icon: Icons.hourglass_top_outlined,
                    ),
                  ),
                MgTextField(
                  controller: _title,
                  label: l10n.propertyTitleLabel,
                  hint: l10n.propertyTitleHint,
                  enabled: !_readOnly,
                  maxLength: 120,
                  errorText: _errorFor(PropertyFormField.title),
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: AppSpacing.lg),
                MgTextField(
                  controller: _description,
                  label: l10n.propertyDescriptionLabel,
                  hint: l10n.propertyDescriptionHint,
                  enabled: !_readOnly,
                  maxLines: 5,
                  minLines: 3,
                  errorText: _errorFor(PropertyFormField.description),
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: MgDropdown<PropertyCategory>(
                        label: l10n.propertyCategory,
                        value: _category,
                        enabled: !_readOnly,
                        items: PropertyCategory.values
                            .map(
                              (category) => MgDropdownItem<PropertyCategory>(
                                value: category,
                                label: category.label(l10n),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (value) {
                          if (value != null) setState(() => _category = value);
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: MgDropdown<FurnishingStatus>(
                        label: l10n.propertyFurnished,
                        value: _furnishing,
                        enabled: !_readOnly,
                        items: FurnishingStatus.values
                            .map(
                              (status) => MgDropdownItem<FurnishingStatus>(
                                value: status,
                                label: status.label(l10n),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _furnishing = value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: MgTextField(
                        controller: _city,
                        label: l10n.cityLabel,
                        hint: l10n.propertyCityHint,
                        enabled: !_readOnly,
                        errorText: _errorFor(PropertyFormField.city),
                        textCapitalization: TextCapitalization.words,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: MgTextField(
                        controller: _state,
                        label: l10n.stateLabel,
                        hint: l10n.propertyStateHint,
                        enabled: !_readOnly,
                        errorText: _errorFor(PropertyFormField.state),
                        textCapitalization: TextCapitalization.words,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                MgTextField(
                  controller: _locality,
                  label: l10n.localityLabel,
                  hint: l10n.propertyLocalityHint,
                  enabled: !_readOnly,
                  errorText: _errorFor(PropertyFormField.locality),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: AppSpacing.lg),
                MgTextField(
                  controller: _addressLine,
                  label: l10n.propertyAddressLineLabel,
                  enabled: !_readOnly,
                  maxLength: 200,
                  errorText: _errorFor(PropertyFormField.addressLine),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: MgTextField(
                        controller: _landmark,
                        label: l10n.propertyLandmarkLabel,
                        enabled: !_readOnly,
                        maxLength: 120,
                        errorText: _errorFor(PropertyFormField.landmark),
                        textCapitalization: TextCapitalization.words,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: MgTextField(
                        controller: _pinCode,
                        label: l10n.pinCodeLabel,
                        enabled: !_readOnly,
                        maxLength: 6,
                        keyboardType: TextInputType.number,
                        errorText: _errorFor(PropertyFormField.pinCode),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: MgTextField(
                        controller: _monthlyRent,
                        label: l10n.monthlyRentLabel,
                        hint: l10n.propertyRentHint,
                        enabled: !_readOnly,
                        keyboardType: TextInputType.number,
                        errorText: _errorFor(PropertyFormField.monthlyRent),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: MgTextField(
                        controller: _deposit,
                        label: l10n.depositLabel,
                        hint: l10n.propertyDepositHint,
                        enabled: !_readOnly,
                        keyboardType: TextInputType.number,
                        errorText: _errorFor(PropertyFormField.deposit),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: MgTextField(
                        controller: _latitude,
                        label: l10n.propertyLatitudeLabel,
                        enabled: !_readOnly,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        errorText: _errorFor(PropertyFormField.latitude),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: MgTextField(
                        controller: _longitude,
                        label: l10n.propertyLongitudeLabel,
                        enabled: !_readOnly,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        errorText: _errorFor(PropertyFormField.longitude),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _AvailableFromTile(
                  value: _availableFrom,
                  enabled: !_readOnly,
                  onPick: _pickAvailableFrom,
                  onClear: () => setState(() => _availableFrom = null),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  l10n.propertyImagesLabel,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.propertyImagesHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _buildImages(l10n),
                if (_errors[PropertyFormField.images] != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _imageErrorText(l10n, _errors[PropertyFormField.images]!),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                if (!_readOnly)
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: <Widget>[
                      MgButton(
                        label: l10n.propertySaveDraft,
                        icon: Icons.save_outlined,
                        variant: MgButtonVariant.secondary,
                        isLoading: _busy,
                        onPressed: () => _save(submitForReview: false),
                      ),
                      MgButton(
                        label: l10n.propertySubmitForReview,
                        icon: Icons.send_outlined,
                        isLoading: _busy,
                        onPressed: () => _save(submitForReview: true),
                      ),
                    ],
                  ),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
    );
  }

  Widget _buildImages(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final total = _imageUrls.length + _pendingImages.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (var i = 0; i < _imageUrls.length; i++)
              _ImageThumb(
                image: Image.network(
                  _imageUrls[i],
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const ColoredBox(
                    color: Colors.black12,
                    child: Icon(Icons.broken_image_outlined),
                  ),
                ),
                onRemove: _readOnly
                    ? null
                    : () => setState(() => _imageUrls.removeAt(i)),
              ),
            for (var i = 0; i < _pendingImages.length; i++)
              _ImageThumb(
                image: Image.memory(_pendingImages[i].bytes, fit: BoxFit.cover),
                onRemove: _readOnly
                    ? null
                    : () => setState(() => _pendingImages.removeAt(i)),
              ),
          ],
        ),
        if (total == 0)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              l10n.propertyImagesEmpty,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        if (!_readOnly) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          MgButton(
            label: l10n.propertyImagesAdd,
            icon: Icons.add_photo_alternate_outlined,
            variant: MgButtonVariant.secondary,
            size: MgButtonSize.compact,
            onPressed: _busy ? null : _pickImages,
          ),
        ],
      ],
    );
  }

  String? _errorFor(PropertyFormField field) {
    final error = _errors[field];
    if (error == null) return null;
    final l10n = context.l10n;
    if (error == FieldValidationError.required) return l10n.fieldRequired;
    if (error == FieldValidationError.invalidPinCode) {
      return l10n.invalidPinCode;
    }
    return switch (field) {
      PropertyFormField.title => l10n.propertyTitleInvalid,
      PropertyFormField.description => l10n.propertyDescriptionInvalid,
      PropertyFormField.monthlyRent => l10n.propertyRentInvalid,
      PropertyFormField.deposit => l10n.propertyDepositInvalid,
      PropertyFormField.latitude ||
      PropertyFormField.longitude => l10n.propertyCoordinatesInvalid,
      PropertyFormField.images => l10n.propertyImagesInvalid,
      _ => l10n.propertyTextInvalid,
    };
  }

  String _imageErrorText(AppLocalizations l10n, FieldValidationError error) {
    if (error == FieldValidationError.required) {
      return l10n.propertyImageRequired;
    }
    return l10n.propertyImagesInvalid;
  }

  Future<void> _pickAvailableFrom() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _availableFrom ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() => _availableFrom = picked);
    }
  }

  Future<void> _pickImages() async {
    final l10n = context.l10n;
    final total = _imageUrls.length + _pendingImages.length;
    final remaining = PropertyDraftValidator.maxImages - total;
    if (remaining <= 0) {
      showErrorSnackBar(context, l10n.propertyImagesLimit);
      return;
    }
    try {
      final picker = ImagePicker();
      final files = await picker.pickMultiImage(
        limit: remaining,
        imageQuality: 80,
      );
      if (files.isEmpty) return;
      final added = <_PendingImage>[];
      for (final file in files.take(remaining)) {
        final bytes = await file.readAsBytes();
        added.add(_PendingImage(bytes: bytes, mimeType: _mimeTypeFor(file)));
      }
      if (!mounted) return;
      setState(() {
        _pendingImages.addAll(added);
        _errors.remove(PropertyFormField.images);
      });
    } catch (_) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.propertyImagesInvalid);
    }
  }

  String _mimeTypeFor(XFile file) {
    final declared = file.mimeType?.toLowerCase();
    if (declared == 'image/jpeg' ||
        declared == 'image/png' ||
        declared == 'image/webp') {
      return declared!;
    }
    final name = file.name.toLowerCase();
    if (name.endsWith('.png')) return 'image/png';
    if (name.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  PropertyDraft _buildDraft(List<String> imageUrls) {
    final deposit = int.tryParse(_deposit.text.trim()) ?? 0;
    final latitude = double.tryParse(_latitude.text.trim());
    final longitude = double.tryParse(_longitude.text.trim());
    String? optional(TextEditingController controller) {
      final value = controller.text.trim();
      return value.isEmpty ? null : value;
    }

    return PropertyDraft(
      title: _title.text.trim(),
      description: _description.text.trim(),
      category: _category,
      city: _city.text.trim(),
      state: _state.text.trim(),
      locality: _locality.text.trim(),
      addressLine: optional(_addressLine),
      landmark: optional(_landmark),
      pinCode: optional(_pinCode),
      latitude: latitude,
      longitude: longitude,
      monthlyRent: int.tryParse(_monthlyRent.text.trim()) ?? 0,
      deposit: deposit < 0 ? 0 : deposit,
      furnishing: _furnishing,
      imageUrls: imageUrls,
      availableFrom: _availableFrom,
    );
  }

  Future<void> _save({required bool submitForReview}) async {
    if (_busy || _readOnly) return;
    final l10n = context.l10n;
    final deps = context.deps;
    final uid = deps.auth.session?.user.uid;
    if (uid == null) {
      showErrorSnackBar(context, l10n.signInRequired);
      return;
    }
    final imageCount = _imageUrls.length + _pendingImages.length;
    final errors = PropertyDraftValidator.validate(
      title: _title.text,
      description: _description.text,
      city: _city.text,
      state: _state.text,
      locality: _locality.text,
      addressLine: _addressLine.text,
      landmark: _landmark.text,
      pinCode: _pinCode.text,
      monthlyRent: _monthlyRent.text,
      deposit: _deposit.text,
      latitude: _latitude.text,
      longitude: _longitude.text,
      imageCount: imageCount,
      requireImage: submitForReview,
    );
    setState(() => _errors = errors);
    if (errors.isNotEmpty) {
      final imageError = errors[PropertyFormField.images];
      if (imageError != null && imageError == FieldValidationError.required) {
        showErrorSnackBar(context, l10n.propertyImageRequired);
      } else {
        showErrorSnackBar(
          context,
          l10n.errorMessage(AppErrorCode.invalidInput),
        );
      }
      return;
    }

    if (submitForReview) {
      final confirmed = await showMgConfirmationDialog(
        context,
        title: l10n.propertySubmitConfirmTitle,
        body: l10n.propertySubmitConfirmBody,
        confirmLabel: l10n.propertySubmitForReview,
      );
      if (!confirmed || !mounted) return;
    }

    setState(() => _busy = true);
    try {
      var propertyId = _propertyId;
      if (propertyId == null) {
        final created = await deps.propertyRepository.saveProperty(
          draft: _buildDraft(const <String>[]),
          submitForReview: false,
        );
        propertyId = created.propertyId;
        if (!mounted) return;
        setState(() => _propertyId = propertyId);
      }

      // Upload any newly picked photos to the owner's property folder.
      while (_pendingImages.isNotEmpty) {
        final pending = _pendingImages.first;
        final url = await deps.mediaStorage.uploadPropertyImage(
          propertyId: propertyId,
          bytes: pending.bytes,
          mimeType: pending.mimeType,
        );
        if (!mounted) return;
        setState(() {
          _imageUrls.add(url);
          _pendingImages.removeAt(0);
        });
      }

      final needsSecondSave =
          submitForReview || _imageUrls.isNotEmpty || _isEditing;
      if (needsSecondSave) {
        await deps.propertyRepository.saveProperty(
          propertyId: propertyId,
          draft: _buildDraft(List<String>.unmodifiable(_imageUrls)),
          submitForReview: submitForReview,
        );
      }
      if (!mounted) return;
      showSuccessSnackBar(
        context,
        submitForReview
            ? l10n.propertySubmittedForReview
            : l10n.propertySavedDraft,
      );
      context.pop(true);
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _AvailableFromTile extends StatelessWidget {
  const _AvailableFromTile({
    required this.value,
    required this.enabled,
    required this.onPick,
    required this.onClear,
  });

  final DateTime? value;
  final bool enabled;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.event_available_outlined, size: 20),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.propertyAvailableFromLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  value == null
                      ? l10n.propertyAvailableFromNone
                      : Formatters.date(value!),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          if (value != null && enabled)
            IconButton(
              tooltip: l10n.actionRemove,
              onPressed: onClear,
              icon: const Icon(Icons.close, size: 18),
            ),
          TextButton(
            onPressed: enabled ? onPick : null,
            child: Text(l10n.actionChange),
          ),
        ],
      ),
    );
  }
}

class _ImageThumb extends StatelessWidget {
  const _ImageThumb({required this.image, this.onRemove});

  final Widget image;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      width: 112,
      height: 84,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            child: image,
          ),
          if (onRemove != null)
            Positioned(
              right: 2,
              top: 2,
              child: Material(
                color: Colors.black54,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onRemove,
                  child: Tooltip(
                    message: l10n.actionRemove,
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.close, size: 16, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
