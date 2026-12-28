import 'package:ecofuel/gas_station_list/enum/fuel_type.dart';
import 'package:ecofuel/gas_station_list/enum/travel_time.dart';
import 'package:ecofuel/place_search/widget/search_option_chips.dart';
import 'package:ecofuel/place_search/widget/search_sheet_parts.dart';
import 'package:ecofuel/preferences/model/user_preferences.dart';
import 'package:ecofuel/preferences/widget/fuel_choice.dart';
import 'package:ecofuel/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Carburants et temps de route, demandés à la première ouverture et
/// modifiables ensuite depuis la carte.
class PreferencesPage extends StatefulWidget {
  const PreferencesPage({super.key, required this.onSaved, this.initial});

  /// `null` à la première ouverture.
  final UserPreferences? initial;

  final ValueChanged<UserPreferences> onSaved;

  /// Ouvre les réglages ; résout à `null` si l'utilisateur revient en arrière.
  static Future<UserPreferences?> open(
    BuildContext context, {
    required UserPreferences initial,
  }) {
    return Navigator.of(context).push<UserPreferences>(
      MaterialPageRoute(
        builder: (context) => PreferencesPage(
          initial: initial,
          onSaved: (preferences) => Navigator.of(context).pop(preferences),
        ),
      ),
    );
  }

  @override
  State<PreferencesPage> createState() => _PreferencesPageState();
}

class _PreferencesPageState extends State<PreferencesPage> {
  late List<FuelType> _fuels = [
    ?widget.initial?.fuel,
    ?widget.initial?.secondFuel,
  ];

  late TravelTime _travelTime =
      widget.initial?.travelTime ?? TravelTime.fifteenMinutes;

  bool get _isFirstOpening => widget.initial == null;

  void _submit() {
    widget.onSaved(
      UserPreferences(
        fuel: _fuels.first,
        secondFuel: _fuels.elementAtOrNull(1),
        travelTime: _travelTime,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      appBar: _isFirstOpening
          ? null
          : AppBar(backgroundColor: context.colors.surface),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                children: [
                  Text(
                    _isFirstOpening ? 'Bienvenue sur EcoFuel' : 'Mes réglages',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: context.colors.onSurface,
                    ),
                  ),
                  if (_isFirstOpening)
                    const _Hint('Deux questions, et on ne te les repose plus.'),
                  const SizedBox(height: 28),
                  const _SectionTitle('Quel carburant ?'),
                  const _Hint(
                    'Un ou deux. Les stations sont classées au prix du premier.',
                  ),
                  const SizedBox(height: 10),
                  FuelChoice(
                    selected: _fuels,
                    onChanged: (fuels) => setState(() => _fuels = fuels),
                  ),
                  const SizedBox(height: 28),
                  SearchOptionChips<TravelTime>(
                    title: 'Combien de temps de route au maximum ?',
                    values: TravelTime.values,
                    labelOf: (travelTime) => travelTime.label,
                    selected: _travelTime,
                    onSelected: (travelTime) =>
                        setState(() => _travelTime = travelTime),
                  ),
                  const _Hint('Sans compter les bouchons.'),
                  const SizedBox(height: 28),
                  const _SectionTitle('Des stations favorites ?'),
                  const _Hint(
                    'Si tu veux : touche l\'étoile d\'une station dans la '
                    'liste. Tu la retrouves avec le bouton étoile de la carte.',
                  ),
                ],
              ),
            ),
            SearchSubmitBar(onPressed: _fuels.isEmpty ? null : _submit),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: context.colors.onSurface,
    ),
  );
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 14,
        height: 1.4,
        color: context.colors.onSurfaceMuted,
      ),
    ),
  );
}
