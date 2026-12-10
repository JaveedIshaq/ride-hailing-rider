import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rider_app/core/design_system/tokens.dart';
import 'package:rider_app/core/widgets/keyboard.dart';
import 'package:rider_app/features/ride/data/mock/mock_data.dart';
import 'package:rider_app/features/ride/data/model/place.dart';
import 'package:rider_app/features/ride/logic/ride_controller.dart';
import 'package:rider_app/features/ride/ui/widgets/ride_widgets.dart';

enum _Field { pickup, destination }

/// Screen 3: choose pickup and destination (searches a mock place list).
class PlacePickerScreen extends ConsumerStatefulWidget {
  const PlacePickerScreen({super.key});

  @override
  ConsumerState<PlacePickerScreen> createState() => _PlacePickerScreenState();
}

class _PlacePickerScreenState extends ConsumerState<PlacePickerScreen> {
  Place? _pickup = mockCurrentPlace;
  Place? _destination;
  _Field _active = _Field.destination;
  final _pickupCtrl = TextEditingController(text: mockCurrentPlace.name);
  final _destCtrl = TextEditingController();
  final _destFocus = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _destFocus.requestFocus());
  }

  @override
  void dispose() {
    _pickupCtrl.dispose();
    _destCtrl.dispose();
    _destFocus.dispose();
    super.dispose();
  }

  List<Place> get _results {
    final q = _query.trim().toLowerCase();
    return [
      for (final p in mockPlaces)
        if (q.isEmpty || p.name.toLowerCase().contains(q) || p.address.toLowerCase().contains(q)) p,
    ];
  }

  void _choose(Place p) {
    setState(() {
      if (_active == _Field.pickup) {
        _pickup = p;
        _pickupCtrl.text = p.name;
      } else {
        _destination = p;
        _destCtrl.text = p.name;
      }
      _query = '';
    });
    if (_pickup != null && _destination != null) _submit();
  }

  void _submit() {
    hideKeyboard(); // close the keyboard first, before anything async
    final pickup = _pickup;
    final destination = _destination;
    if (pickup == null || destination == null) return;
    if (pickup.id == destination.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pickup and destination must be different.')),
      );
      return;
    }
    ref.read(rideControllerProvider.notifier).estimate(pickup, destination);
    context.pushReplacement('/home/ride');
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    return Scaffold(
      appBar: AppBar(title: const Text('Plan your ride')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Column(
              children: [
                _field(
                  key: const Key('pickup-field'),
                  controller: _pickupCtrl,
                  hint: 'Pickup',
                  marker: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AkPalette.ink, width: 3)),
                  ),
                  field: _Field.pickup,
                ),
                const SizedBox(height: 8),
                _field(
                  key: const Key('destination-field'),
                  controller: _destCtrl,
                  hint: 'Where to?',
                  marker: Container(width: 11, height: 11, color: AkPalette.ink),
                  field: _Field.destination,
                  focusNode: _destFocus,
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: results.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No places match your search.', style: TextStyle(color: AkPalette.textSecondary)),
                    ),
                  )
                : ListView.separated(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const Divider(indent: 76),
                    itemBuilder: (context, i) {
                      final p = results[i];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        leading: const IconTile(icon: Icons.place_outlined, size: 40),
                        title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(p.address),
                        onTap: () => _choose(p),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required Key key,
    required TextEditingController controller,
    required String hint,
    required Widget marker,
    required _Field field,
    FocusNode? focusNode,
  }) {
    return Row(
      children: [
        SizedBox(width: 20, child: Center(child: marker)),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            key: key,
            controller: controller,
            focusNode: focusNode,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(hintText: hint, isDense: true),
            onTap: () => setState(() {
              _active = field;
              _query = '';
            }),
            onChanged: (v) => setState(() {
              _active = field;
              _query = v;
              if (field == _Field.pickup) _pickup = null;
              if (field == _Field.destination) _destination = null;
            }),
            onSubmitted: (_) {
              hideKeyboard();
              final r = _results;
              if (r.isNotEmpty) _choose(r.first);
            },
          ),
        ),
      ],
    );
  }
}
