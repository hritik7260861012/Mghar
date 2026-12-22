import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/status_l10n.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/verification_models.dart';
import '../../shared/layout/dashboard_scaffold.dart';
import '../../shared/widgets/mg_button.dart';
import '../../shared/widgets/mg_cards.dart';
import '../../shared/widgets/mg_feedback.dart';
import '../../shared/widgets/mg_state_views.dart';

class _PendingDocument {
  const _PendingDocument({required this.bytes, required this.mimeType});

  final Uint8List bytes;
  final String mimeType;
}

class OwnerVerificationScreen extends StatefulWidget {
  const OwnerVerificationScreen({super.key});

  @override
  State<OwnerVerificationScreen> createState() =>
      _OwnerVerificationScreenState();
}

class _OwnerVerificationScreenState extends State<OwnerVerificationScreen> {
  static const int _maxDocuments = 5;

  Future<OwnerVerification?>? _future;
  OwnerVerification? _verification;
  final List<_PendingDocument> _pending = <_PendingDocument>[];
  bool _busy = false;
  bool _picking = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= _load();
  }

  Future<OwnerVerification?> _load() async {
    final uid = context.deps.auth.session?.user.uid;
    if (uid == null) return null;
    final result = await context.deps.verificationRepository.getForOwner(uid);
    if (mounted) {
      setState(() => _verification = result);
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return DashboardScaffold(
      title: l10n.dashboardVerification,
      subtitle: l10n.ownerVerificationSubtitle,
      currentPath: AppRoutes.ownerVerification,
      navigation: DashboardNavigation.owner(l10n),
      child: FutureBuilder<OwnerVerification?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(height: 280, child: MgLoadingView());
          }
          if (snapshot.hasError) {
            return MgErrorView(
              error: snapshot.error is AppException
                  ? snapshot.error as AppException
                  : null,
              onRetry: () => setState(() => _future = _load()),
            );
          }
          final verification =
              snapshot.data ??
              OwnerVerification(uid: context.deps.auth.session?.user.uid ?? '');
          final status = verification.status;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            l10n.ownerVerificationStatusLabel,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        MgBadge(
                          label: status.label(l10n),
                          tone: switch (status) {
                            VerificationStatus.notSubmitted =>
                              MgBadgeTone.neutral,
                            VerificationStatus.pending => MgBadgeTone.warning,
                            VerificationStatus.approved => MgBadgeTone.success,
                            VerificationStatus.rejected => MgBadgeTone.danger,
                          },
                        ),
                      ],
                    ),
                    if (verification.submittedAt != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${l10n.adminVerificationSubmittedAt}: '
                        '${Formatters.dateTime(verification.submittedAt!)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Text(switch (status) {
                      VerificationStatus.notSubmitted =>
                        l10n.ownerVerificationDocsHint,
                      VerificationStatus.pending =>
                        l10n.ownerVerificationPendingNotice,
                      VerificationStatus.approved =>
                        l10n.ownerVerificationApprovedNotice,
                      VerificationStatus.rejected =>
                        l10n.ownerVerificationRejectedNotice,
                    }, style: theme.textTheme.bodyMedium),
                    if (status == VerificationStatus.rejected &&
                        verification.reviewNotes != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.errorContainer.withValues(
                            alpha: 0.5,
                          ),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.ownerVerificationNotesLabel,
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(verification.reviewNotes!),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                l10n.ownerVerificationDocsLabel,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (verification.documentPaths.isEmpty && _pending.isEmpty)
                Text(
                  l10n.ownerVerificationNoDocuments,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else ...<Widget>[
                for (var i = 0; i < verification.documentPaths.length; i++)
                  _DocumentRow(
                    label: '${l10n.ownerVerificationDocumentLabel} ${i + 1}',
                    trailing: _fileName(verification.documentPaths[i]),
                  ),
                for (var i = 0; i < _pending.length; i++)
                  _DocumentRow(
                    label:
                        '${l10n.ownerVerificationDocumentLabel} '
                        '${verification.documentPaths.length + i + 1}',
                    trailing: null,
                    onRemove: _busy || _picking
                        ? null
                        : () => setState(() => _pending.removeAt(i)),
                  ),
              ],
              if (status == VerificationStatus.notSubmitted ||
                  status == VerificationStatus.rejected) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                if (status == VerificationStatus.rejected) ...<Widget>[
                  Text(
                    l10n.ownerVerificationResubmitHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  children: <Widget>[
                    MgButton(
                      label: l10n.ownerVerificationUploadDocuments,
                      icon: Icons.upload_file_outlined,
                      variant: MgButtonVariant.secondary,
                      isLoading: _picking,
                      onPressed: _busy ? null : _pickDocuments,
                    ),
                    MgButton(
                      label: l10n.ownerVerificationSubmit,
                      icon: Icons.verified_outlined,
                      isLoading: _busy,
                      onPressed: _picking ? null : _submit,
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.xxl),
            ],
          );
        },
      ),
    );
  }

  String _fileName(String path) {
    final parts = path.split('/');
    return parts.isEmpty ? path : parts.last;
  }

  Future<void> _pickDocuments() async {
    if (_picking || _busy) return;
    final l10n = context.l10n;
    final existing = _verification?.documentPaths.length ?? 0;
    final remaining = _maxDocuments - existing - _pending.length;
    if (remaining <= 0) {
      showErrorSnackBar(context, l10n.propertyImagesLimit);
      return;
    }
    setState(() => _picking = true);
    try {
      final files = await ImagePicker().pickMultiImage(
        limit: remaining,
        imageQuality: 85,
      );
      final added = <_PendingDocument>[];
      for (final file in files.take(remaining)) {
        final bytes = await file.readAsBytes();
        added.add(_PendingDocument(bytes: bytes, mimeType: _mimeTypeFor(file)));
      }
      if (!mounted) return;
      setState(() => _pending.addAll(added));
    } catch (_) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.propertyImagesInvalid);
    } finally {
      if (mounted) setState(() => _picking = false);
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

  Future<void> _submit() async {
    if (_busy) return;
    final l10n = context.l10n;
    final deps = context.deps;
    final uid = deps.auth.session?.user.uid;
    if (uid == null) {
      showErrorSnackBar(context, l10n.signInRequired);
      return;
    }
    final existing = _verification?.documentPaths ?? const <String>[];
    if (existing.isEmpty && _pending.isEmpty) {
      showErrorSnackBar(context, l10n.ownerVerificationNoDocuments);
      return;
    }
    setState(() => _busy = true);
    try {
      final uploaded = <String>[];
      for (final doc in _pending) {
        final path = await deps.mediaStorage.uploadVerificationDocument(
          uid: uid,
          bytes: doc.bytes,
          mimeType: doc.mimeType,
        );
        uploaded.add(path);
      }
      final combined = <String>[...existing, ...uploaded];
      final deduped = combined.toSet().toList(growable: false);
      if (deduped.length > _maxDocuments) {
        throw const AppException(AppErrorCode.invalidInput);
      }
      await deps.verificationRepository.submit(documentPaths: deduped);
      if (!mounted) return;
      setState(() {
        _pending.clear();
        _future = _load();
      });
      showSuccessSnackBar(context, l10n.ownerVerificationSubmitted);
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({required this.label, this.trailing, this.onRemove});

  final String label;
  final String? trailing;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.description_outlined, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: theme.textTheme.titleSmall),
                if (trailing != null)
                  Text(
                    trailing!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (onRemove != null)
            IconButton(
              tooltip: l10n.actionRemove,
              onPressed: onRemove,
              icon: const Icon(Icons.close, size: 18),
            ),
        ],
      ),
    );
  }
}
