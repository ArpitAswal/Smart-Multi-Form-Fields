import 'package:flutter/material.dart';
import 'package:smart_multi_form_fields/smart_multi_form_fields.dart';

/// A model keeps the submitted ID independent from its readable label.
class DemoProduct {
  const DemoProduct(this.id, this.name, this.category);
  final String id;
  final String name;
  final String category;
}

/// Demonstrates local filtering, remote suggestions and app-owned history.
class SelectDemoScreen extends StatefulWidget {
  const SelectDemoScreen({super.key});

  @override
  State<SelectDemoScreen> createState() => _SelectDemoScreenState();
}

class _SelectDemoScreenState extends State<SelectDemoScreen> {
  final _countryKey = GlobalKey<SmartBaseShellState>();
  final _productKey = GlobalKey<SmartBaseShellState>();
  final _controlledKey = GlobalKey<SmartBaseShellState>();
  final _styledKey = GlobalKey<SmartBaseShellState>();
  final _styledFocusNode = FocusNode();
  final _controller = SmartSelectController<String>();
  // Seed app-owned history so the empty-query behavior is visible immediately.
  List<DemoProduct> _recent = const [
    DemoProduct('p-3', 'MacBook Air', 'Computers'),
  ];
  String _summary = '';

  static const _catalog = [
    DemoProduct('p-1', 'Pixel 10', 'Phones'),
    DemoProduct('p-2', 'Pixel Buds', 'Audio'),
    DemoProduct('p-3', 'MacBook Air', 'Computers'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    _styledFocusNode.dispose();
    super.dispose();
  }

  Future<List<DemoProduct>> _searchProducts(String query) async {
    // Simulate an API. Replace this function with an app's network request.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (query.toLowerCase() == 'error') throw StateError('Demo failure');
    return _catalog
        .where(
          (product) => product.name.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Select Field Demo')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Local country search'),
        SmartFormField(
          key: _countryKey,
          config: SmartSelectConfig<String>(
            label: 'Country',
            hint: 'Type a country name',
            helperText: 'Choose a country.',
            isRequired: true,
            showClearButton: true,
            // Validation begins after the user edits or selects a value.
            validateMode: AutovalidateMode.onUserInteraction,
            items: const ['India', 'Japan', 'Canada'],
            // The form submits an ISO code while people see a country name.
            itemId: (country) =>
                {'India': 'IN', 'Japan': 'JP', 'Canada': 'CA'}[country]!,
            itemLabel: (country) => country,
            // Search ignores letter case by default. Set isCaseSensitive to
            // true when your product needs exact uppercase/lowercase matching.
            // Tap the arrow to toggle options. Tapping the field keeps the
            // selection until the user edits the text or clears it.
            isCaseSensitive: false,
            // Canada stays visible to demonstrate a disabled choice.
            isItemEnabled: (country) => country != 'Canada',
            // Japan demonstrates a separate business-rule rejection after tap.
            selectionValidator: (country) =>
                country == 'Japan' ? 'Japan is unavailable in this demo' : null,
          ),
        ),
        const SizedBox(height: 24),
        const Text('Case-sensitive role'),
        SmartFormField(
          config: SmartSelectConfig<String>(
            label: 'Access role',
            hint: 'Type Admin or Guest',
            helperText: 'Choose a role.',
            items: const ['Admin', 'Guest'],
            itemId: (role) => role.toLowerCase(),
            itemLabel: (role) => role,
            // Lowercase "admin" stays unselected. The arrow remains available
            // when the clear button is hidden.
            isCaseSensitive: true,
            showClearButton: false,
          ),
        ),
        const SizedBox(height: 24),
        const Text('Remote product search'),
        SmartFormField(
          key: _productKey,
          config: SmartSelectConfig<DemoProduct>(
            label: 'Product',
            hint: 'Try Pixel, xyz, or error',
            helperText: 'Search products or choose a recent one.',
            isRequired: true,
            // The catalog simulates the backend inside _searchProducts.
            // Leave local items empty to demonstrate remote-only suggestions.
            items: const [],
            // The app supplies history. With an empty query, recent options
            // appear before local items. They do not preselect the field.
            recentItems: _recent,
            search: _searchProducts,
            // Debounce limits requests while typing. The search function's
            // separate delay above simulates network latency.
            debounce: const Duration(milliseconds: 300),
            minQueryLength: 2,
            // Adjust the gap between the field and its suggestions in logical pixels.
            menuSpacing: 4,
            itemId: (product) => product.id,
            itemLabel: (product) => product.name,
            // Custom rows can show any model data. Without this callback,
            // the menu displays only itemLabel.
            itemBuilder: (context, product) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name),
                Text(
                  product.category,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            onSelected: (product) {
              if (product != null) {
                // The host app owns history. A production app can persist it.
                setState(
                  () => _recent = [
                    product,
                    ..._recent.where((p) => p.id != product.id),
                  ],
                );
              }
            },
          ),
        ),
        const SizedBox(height: 24),
        const Text('Combined product search'),
        SmartFormField(
          config: SmartSelectConfig<DemoProduct>(
            label: 'Combined Search',
            hint: 'Type Pixel',
            // Local matches appear immediately. Remote results join later.
            // Matching IDs collapse to one row, with the local item first.
            items: const [DemoProduct('p-1', 'Pixel 10', 'Phones')],
            search: _searchProducts,
            minQueryLength: 2,
            itemId: (product) => product.id,
            itemLabel: (product) => product.name,
          ),
        ),
        const SizedBox(height: 24),
        const Text('Styled team selection'),
        SmartFormField(
          key: _styledKey,
          config: SmartSelectConfig<String>(
            label: 'Team',
            hint: 'Choose a team',
            helperText: 'Choose a team.',
            isRequired: true,
            // The host screen owns this node and disposes it above.
            focusNode: _styledFocusNode,
            // These styles affect the label, selected text, hint, helper, and
            // validation error without changing the app's theme.
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.indigo,
            ),
            inputStyle: const TextStyle(color: Colors.indigo, fontSize: 18),
            hintStyle: const TextStyle(color: Colors.deepPurple),
            helperStyle: const TextStyle(color: Colors.teal),
            errorStyle: const TextStyle(color: Colors.deepOrange),
            items: const ['Engineering', 'Design'],
            itemId: (team) => team,
            itemLabel: (team) => team,
          ),
        ),
        Wrap(
          children: [
            TextButton(
              onPressed: () => _styledFocusNode.requestFocus(),
              child: const Text('Focus team'),
            ),
            TextButton(
              onPressed: () => _styledKey.currentState?.validate(),
              child: const Text('Validate team'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SmartFormField(
          key: _controlledKey,
          config: SmartSelectConfig<String>(
            label: 'Controlled choice',
            helperText: 'Use the button to choose a value from app state',
            searchable: false,
            isRequired: true,
            items: const ['Standard', 'Express'],
            selectionController: _controller,
            initialSelection: 'Standard',
            itemId: (item) => item.toLowerCase(),
            itemLabel: (item) => item,
            // Controller values are validated against enabled options by ID.
          ),
        ),
        const SizedBox(height: 24),
        SmartFormField(
          config: SmartSelectConfig<String>(
            label: 'Disabled field example',
            enabled: false,
            initialSelection: 'Archived',
            items: const ['Archived'],
            itemId: (item) => item,
            itemLabel: (item) => item,
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              onPressed: () => _controller.value = 'Express',
              child: const Text('Set Express'),
            ),
            TextButton(
              onPressed: () => _controlledKey.currentState?.reset(),
              child: const Text('Reset controlled'),
            ),
            FilledButton(
              onPressed: () {
                final a = _countryKey.currentState?.validate();
                final b = _productKey.currentState?.validate();
                final c = _controlledKey.currentState?.validate();
                setState(
                  () => _summary = a == null && b == null && c == null
                      ? 'Country ID: ${_countryKey.currentState?.value}, product ID: ${_productKey.currentState?.value}, Choice: ${_controlledKey.currentState?.value}'
                      : 'Select a valid country and product',
                );
              },
              child: const Text('Validate and read IDs'),
            ),
          ],
        ),
        Text(_summary),
      ],
    ),
  );
}
