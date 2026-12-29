import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/auth_controller.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/favorite_record.dart';
import '../../data/models/property.dart';
import '../../shared/layout/public_scaffold.dart';
import '../../shared/widgets/mg_button.dart';
import '../../shared/widgets/mg_cards.dart';
import '../../shared/widgets/mg_dropdown.dart';
import '../../shared/widgets/mg_feedback.dart';
import '../../shared/widgets/mg_state_views.dart';
import '../../shared/widgets/mg_text_field.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  PropertyCategory? _category;

  late Future<List<Property>> _featured;
  late Future<List<Property>> _latest;
  StreamSubscription<List<FavoriteRecord>>? _favoritesSubscription;
  Set<String> _favoriteIds = <String>{};
  String? _favoritesUid;
  AuthController? _auth;

  static const List<String> _popularCities = <String>[
    'Bengaluru',
    'Mumbai',
    'Delhi',
    'Pune',
    'Hyderabad',
    'Chennai',
    'Ahmedabad',
    'Jaipur',
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _load();
    _syncFavorites();
    _auth = context.deps.auth;
    _auth!.addListener(_syncFavorites);
  }

  bool _initialized = false;

  void _load() {
    final repository = context.deps.propertyRepository;
    _featured = repository.featured(limit: 6);
    _latest = repository.latest(limit: 6);
  }

  void _refresh() {
    setState(_load);
  }

  void _syncFavorites() {
    final auth = context.deps.auth;
    final uid = auth.session?.user.uid;
    if (uid == _favoritesUid) return;
    _favoritesUid = uid;
    _favoritesSubscription?.cancel();
    if (uid == null) {
      if (mounted) setState(() => _favoriteIds = <String>{});
      return;
    }
    _favoritesSubscription = context.deps.propertyRepository
        .watchFavorites(uid)
        .listen((favorites) {
          if (!mounted) return;
          setState(() {
            _favoriteIds = favorites
                .map((favorite) => favorite.propertyId)
                .toSet();
          });
        });
  }

  @override
  void dispose() {
    _auth?.removeListener(_syncFavorites);
    _favoritesSubscription?.cancel();
    _cityController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;

    return PublicScaffold(
      currentPath: AppRoutes.home,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: AppSpacing.xl),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(flex: 6, child: _heroCopy(context)),
                const SizedBox(width: AppSpacing.xxl),
                Expanded(flex: 4, child: _searchCard(context)),
              ],
            )
          else ...<Widget>[
            _heroCopy(context),
            const SizedBox(height: AppSpacing.xl),
            _searchCard(context),
          ],
          const SizedBox(height: AppSpacing.xxxl),
          MgSectionHeader(
            title: l10n.browseByCategory,
            subtitle: l10n.heroSubtitle,
          ),
          const SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900 ? 4 : 2;
              final itemWidth =
                  (constraints.maxWidth - (columns - 1) * AppSpacing.md) /
                  columns;
              return Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: PropertyCategory.values
                    .map(
                      (category) => SizedBox(
                        width: itemWidth,
                        child: CategoryCard(
                          category: category,
                          onTap: () => _openCategory(category),
                        ),
                      ),
                    )
                    .toList(growable: false),
              );
            },
          ),
          const SizedBox(height: AppSpacing.xxxl),
          _PropertiesSection(
            title: l10n.featuredPropertiesTitle,
            future: _featured,
            favoriteIds: _favoriteIds,
            onToggleFavorite: _toggleFavorite,
            onRetry: _refresh,
            onViewAll: () => context.push(AppRoutes.search),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          _PropertiesSection(
            title: l10n.latestPropertiesTitle,
            future: _latest,
            favoriteIds: _favoriteIds,
            onToggleFavorite: _toggleFavorite,
            onRetry: _refresh,
            onViewAll: () => context.push(AppRoutes.search),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          Text(l10n.popularCitiesTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: _popularCities
                .map(
                  (city) => ActionChip(
                    label: Text(city),
                    avatar: const Icon(Icons.place_outlined, size: 16),
                    onPressed: () =>
                        context.push('${AppRoutes.search}?city=$city'),
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          _RoleCallToAction(isWide: isWide),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Widget _heroCopy(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.brandOrangeSoft,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          ),
          child: Text(
            l10n.heroEyebrow,
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.brandOrange,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.heroTitle,
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.08,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            l10n.heroSubtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.55,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            MgBadge(
              label: l10n.profileVerified,
              tone: MgBadgeTone.success,
              icon: Icons.verified_outlined,
            ),
            MgBadge(
              label: l10n.locationExternalNotice,
              tone: MgBadgeTone.info,
              icon: Icons.map_outlined,
            ),
          ],
        ),
      ],
    );
  }

  Widget _searchCard(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.dashboardSearchProperties,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          MgTextField(
            controller: _cityController,
            label: l10n.searchCityLabel,
            hint: l10n.searchCityHint,
            prefixIcon: Icons.place_outlined,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.md),
          MgDropdown<PropertyCategory?>(
            label: l10n.propertyTypeLabel,
            value: _category,
            hint: l10n.anyPropertyType,
            items: <MgDropdownItem<PropertyCategory?>>[
              MgDropdownItem<PropertyCategory?>(
                value: null,
                label: l10n.anyPropertyType,
              ),
              ...PropertyCategory.values.map(
                (category) => MgDropdownItem<PropertyCategory?>(
                  value: category,
                  label: category.label(l10n),
                ),
              ),
            ],
            onChanged: (value) => setState(() => _category = value),
          ),
          const SizedBox(height: AppSpacing.md),
          MgTextField(
            controller: _budgetController,
            label: l10n.maxMonthlyRentLabel,
            hint: '25000',
            keyboardType: TextInputType.number,
            prefixIcon: Icons.currency_rupee,
            textInputAction: TextInputAction.search,
            onFieldSubmitted: (_) => _search(),
          ),
          const SizedBox(height: AppSpacing.lg),
          MgButton(
            label: l10n.actionSearch,
            icon: Icons.search,
            expand: true,
            onPressed: _search,
          ),
        ],
      ),
    );
  }

  void _search() {
    final criteria = PropertySearchCriteria(
      city: _cityController.text.trim().isEmpty
          ? null
          : _cityController.text.trim(),
      category: _category,
      maxMonthlyRent: int.tryParse(_budgetController.text.trim()),
    );
    context.push(
      Uri(
        path: AppRoutes.search,
        queryParameters: criteria.toQueryParameters(),
      ).toString(),
    );
  }

  void _openCategory(PropertyCategory category) {
    context.push('${AppRoutes.search}?category=${category.value}');
  }

  Future<void> _toggleFavorite(Property property) async {
    final auth = context.deps.auth;
    final session = auth.session;
    if (session == null) {
      showMgSnackBar(context, context.l10n.signInRequiredBody);
      context.push(AppRoutes.loginWithRedirect(AppRoutes.home));
      return;
    }
    final repository = context.deps.propertyRepository;
    try {
      if (_favoriteIds.contains(property.id)) {
        await repository.removeFavorite(
          uid: session.user.uid,
          propertyId: property.id,
        );
      } else {
        await repository.addFavorite(uid: session.user.uid, property: property);
      }
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, context.l10n.errorMessage(error.code));
    }
  }
}

class _PropertiesSection extends StatelessWidget {
  const _PropertiesSection({
    required this.title,
    required this.future,
    required this.favoriteIds,
    required this.onToggleFavorite,
    required this.onRetry,
    required this.onViewAll,
  });

  final String title;
  final Future<List<Property>> future;
  final Set<String> favoriteIds;
  final Future<void> Function(Property property) onToggleFavorite;
  final VoidCallback onRetry;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        MgSectionHeader(
          title: title,
          actionLabel: l10n.actionViewAll,
          onAction: onViewAll,
        ),
        const SizedBox(height: AppSpacing.lg),
        FutureBuilder<List<Property>>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const MgLoadingView();
            }
            if (snapshot.hasError) {
              return MgErrorView(
                error: snapshot.error is AppException
                    ? snapshot.error as AppException
                    : null,
                onRetry: onRetry,
              );
            }
            final properties = snapshot.data ?? const <Property>[];
            if (properties.isEmpty) {
              return MgEmptyView(
                title: l10n.noPropertiesTitle,
                body: l10n.noPropertiesBody,
                icon: Icons.home_work_outlined,
              );
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                final columns = Breakpoints.gridColumns(constraints.maxWidth);
                final itemWidth =
                    (constraints.maxWidth - (columns - 1) * AppSpacing.lg) /
                    columns;
                return Wrap(
                  spacing: AppSpacing.lg,
                  runSpacing: AppSpacing.lg,
                  children: properties
                      .map(
                        (property) => SizedBox(
                          width: itemWidth,
                          child: PropertyCard(
                            property: property,
                            isFavorite: favoriteIds.contains(property.id),
                            onFavoriteToggle: () => onToggleFavorite(property),
                            onTap: () => context.push(
                              '/property/${property.id}',
                              extra: property,
                            ),
                          ),
                        ),
                      )
                      .toList(growable: false),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _RoleCallToAction extends StatelessWidget {
  const _RoleCallToAction({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final renter = _CtaCard(
      icon: Icons.person_search_outlined,
      title: l10n.roleRenterDescription,
      body: l10n.heroSubtitle,
      buttonLabel: l10n.createAccount,
      onPressed: () => context.push(AppRoutes.register),
    );
    final owner = _CtaCard(
      icon: Icons.real_estate_agent_outlined,
      title: l10n.roleOwnerDescription,
      body: l10n.footerTagline,
      buttonLabel: l10n.footerPostProperty,
      onPressed: () => context.push(AppRoutes.ownerDashboard),
      highlighted: true,
    );
    return isWide
        ? IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(child: renter),
                const SizedBox(width: AppSpacing.lg),
                Expanded(child: owner),
              ],
            ),
          )
        : Column(
            children: <Widget>[
              renter,
              const SizedBox(height: AppSpacing.lg),
              owner,
            ],
          );
  }
}

class _CtaCard extends StatelessWidget {
  const _CtaCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.buttonLabel,
    required this.onPressed,
    this.highlighted = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final String buttonLabel;
  final VoidCallback onPressed;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: highlighted ? AppColors.heroGradient : null,
        color: highlighted ? null : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: highlighted
            ? null
            : Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            icon,
            size: 30,
            color: highlighted ? Colors.white : theme.colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: highlighted ? Colors.white : null,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: highlighted
                  ? Colors.white.withValues(alpha: 0.85)
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          MgButton(
            label: buttonLabel,
            variant: highlighted
                ? MgButtonVariant.secondary
                : MgButtonVariant.primary,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}
