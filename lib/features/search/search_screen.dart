import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/auth_controller.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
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

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    this.initialCriteria = const PropertySearchCriteria(),
  });

  final PropertySearchCriteria initialCriteria;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _city;
  late final TextEditingController _budget;
  late final TextEditingController _query;
  late PropertyCategory? _category;
  late Future<List<Property>> _results;
  Set<String> _favorites = <String>{};
  StreamSubscription<List<FavoriteRecord>>? _favoritesSubscription;
  String? _favoritesUid;
  bool _initialized = false;
  AuthController? _auth;

  @override
  void initState() {
    super.initState();
    _city = TextEditingController(text: widget.initialCriteria.city ?? '');
    _budget = TextEditingController(
      text: widget.initialCriteria.maxMonthlyRent?.toString() ?? '',
    );
    _query = TextEditingController(text: widget.initialCriteria.query ?? '');
    _category = widget.initialCriteria.category;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _runSearch();
    _syncFavorites();
    _auth = context.deps.auth;
    _auth!.addListener(_syncFavorites);
  }

  @override
  void dispose() {
    _auth?.removeListener(_syncFavorites);
    _favoritesSubscription?.cancel();
    _city.dispose();
    _budget.dispose();
    _query.dispose();
    super.dispose();
  }

  PropertySearchCriteria get _criteria => PropertySearchCriteria(
    city: _city.text.trim().isEmpty ? null : _city.text.trim(),
    category: _category,
    maxMonthlyRent: int.tryParse(_budget.text.trim()),
    query: _query.text.trim().isEmpty ? null : _query.text.trim(),
  );

  void _runSearch() {
    setState(() {
      _results = context.deps.propertyRepository.search(_criteria, limit: 24);
    });
  }

  void _syncFavorites() {
    final uid = context.deps.auth.session?.user.uid;
    if (uid == _favoritesUid) return;
    _favoritesUid = uid;
    _favoritesSubscription?.cancel();
    if (uid == null) {
      if (mounted) setState(() => _favorites = <String>{});
      return;
    }
    _favoritesSubscription = context.deps.propertyRepository
        .watchFavorites(uid)
        .listen((favorites) {
          if (!mounted) return;
          setState(() {
            _favorites = favorites
                .map((favorite) => favorite.propertyId)
                .toSet();
          });
        });
  }

  Future<void> _toggleFavorite(Property property) async {
    final session = context.deps.auth.session;
    final l10n = context.l10n;
    if (session == null) {
      showMgSnackBar(context, l10n.signInRequiredBody);
      context.push(AppRoutes.loginWithRedirect(AppRoutes.search));
      return;
    }
    try {
      if (_favorites.contains(property.id)) {
        await context.deps.propertyRepository.removeFavorite(
          uid: session.user.uid,
          propertyId: property.id,
        );
      } else {
        await context.deps.propertyRepository.addFavorite(
          uid: session.user.uid,
          property: property,
        );
      }
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PublicScaffold(
      currentPath: AppRoutes.search,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.searchResultsTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          _filterPanel(context),
          const SizedBox(height: AppSpacing.xl),
          FutureBuilder<List<Property>>(
            future: _results,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const MgLoadingView();
              }
              if (snapshot.hasError) {
                return MgErrorView(
                  error: snapshot.error is AppException
                      ? snapshot.error as AppException
                      : null,
                  onRetry: _runSearch,
                );
              }
              final properties = snapshot.data ?? const <Property>[];
              if (properties.isEmpty) {
                return MgEmptyView(
                  title: l10n.noSearchResultsTitle,
                  body: l10n.noPropertiesSearchBody,
                  icon: Icons.search_off,
                  actionLabel: l10n.actionRefresh,
                  onAction: _runSearch,
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    l10n.searchResultsCount(properties.length),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = Breakpoints.gridColumns(
                        constraints.maxWidth,
                      );
                      final itemWidth =
                          (constraints.maxWidth -
                              (columns - 1) * AppSpacing.lg) /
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
                                  isFavorite: _favorites.contains(property.id),
                                  onFavoriteToggle: () =>
                                      _toggleFavorite(property),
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
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _filterPanel(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final fields = <Widget>[
      MgTextField(
        controller: _city,
        label: l10n.searchCityLabel,
        hint: l10n.searchCityHint,
        prefixIcon: Icons.place_outlined,
      ),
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
      MgTextField(
        controller: _budget,
        label: l10n.maxMonthlyRentLabel,
        prefixIcon: Icons.currency_rupee,
        keyboardType: TextInputType.number,
      ),
      MgTextField(
        controller: _query,
        label: l10n.localityLabel,
        prefixIcon: Icons.search,
        onFieldSubmitted: (_) => _runSearch(),
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: <Widget>[
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (var i = 0; i < fields.length; i++) ...<Widget>[
                  Expanded(child: fields[i]),
                  if (i != fields.length - 1)
                    const SizedBox(width: AppSpacing.md),
                ],
              ],
            )
          else
            Column(
              children: <Widget>[
                for (var i = 0; i < fields.length; i++) ...<Widget>[
                  fields[i],
                  if (i != fields.length - 1)
                    const SizedBox(height: AppSpacing.md),
                ],
              ],
            ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: <Widget>[
              const Spacer(),
              MgButton(
                label: l10n.actionRefresh,
                variant: MgButtonVariant.ghost,
                icon: Icons.restart_alt,
                onPressed: () {
                  _city.clear();
                  _budget.clear();
                  _query.clear();
                  setState(() => _category = null);
                  _runSearch();
                },
              ),
              const SizedBox(width: AppSpacing.sm),
              MgButton(
                label: l10n.actionSearch,
                icon: Icons.search,
                onPressed: _runSearch,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
