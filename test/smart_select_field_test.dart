import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_multi_form_fields/smart_multi_form_fields.dart';

void main() {
  for (final closeBySelection in [false, true]) {
    testWidgets(
      'pending result ignored after ${closeBySelection ? 'selection' : 'blur'}',
      (tester) async {
        final pending = Completer<List<String>>();
        final controller = SmartSelectController<String>();
        final key = GlobalKey<SmartBaseShellState>();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SmartFormField(
                key: key,
                config: SmartSelectConfig<String>(
                  items: const ['Local'],
                  selectionController: controller,
                  search: (_) => pending.future,
                  debounce: Duration.zero,
                  itemId: (x) => x,
                  itemLabel: (x) => x,
                ),
              ),
            ),
          ),
        );
        await tester.enterText(find.byType(TextField), 'Loc');
        await tester.pump();
        if (closeBySelection) {
          await tester.tap(find.text('Local'));
        } else {
          FocusManager.instance.primaryFocus?.unfocus();
        }
        await tester.pump();
        pending.complete(['Late']);
        await tester.pumpAndSettle();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        controller.value = 'Late';
        await tester.pumpAndSettle();
        expect(key.currentState!.validate(), isNotNull);
      },
    );
  }

  testWidgets('closing a pending search clears loading', (tester) async {
    final pending = Completer<List<String>>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            config: SmartSelectConfig<String>(
              search: (_) => pending.future,
              debounce: Duration.zero,
              itemId: (x) => x,
              itemLabel: (x) => x,
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byTooltip('Close options'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    pending.complete([]);
    await tester.pumpAndSettle();
  });

  testWidgets('controller updates the object and label for the same ID', (
    tester,
  ) async {
    final oldItem = (id: '1', label: 'Old', enabled: true);
    final newItem = (id: '1', label: 'New', enabled: false);
    final controller =
        SmartSelectController<({String id, String label, bool enabled})>(
          oldItem,
        );
    final key = GlobalKey<SmartBaseShellState>();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            key: key,
            config:
                SmartSelectConfig<({String id, String label, bool enabled})>(
                  items: [oldItem],
                  selectionController: controller,
                  itemId: (x) => x.id,
                  itemLabel: (x) => x.label,
                  isItemEnabled: (x) => x.enabled,
                ),
          ),
        ),
      ),
    );
    controller.value = newItem;
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'New',
    );
    expect(key.currentState!.validate(), isNotNull);
  });

  testWidgets('clearing an open field restores empty-query options', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            config: SmartSelectConfig<String>(
              items: const ['India', 'Japan'],
              itemId: (x) => x,
              itemLabel: (x) => x,
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Ind');
    await tester.pumpAndSettle();
    expect(find.text('Japan'), findsNothing);
    await tester.tap(find.byTooltip('Clear selection'));
    await tester.pumpAndSettle();
    expect(find.text('India'), findsOneWidget);
    expect(find.text('Japan'), findsOneWidget);
  });
  testWidgets(
    'onUserInteraction validates edits and clears on valid selection',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SmartFormField(
              config: SmartSelectConfig<String>(
                label: 'Country',
                isRequired: true,
                validateMode: AutovalidateMode.onUserInteraction,
                items: const ['India'],
                itemId: (x) => x,
                itemLabel: (x) => x,
              ),
            ),
          ),
        ),
      );
      expect(find.text('Select an option from the list'), findsNothing);
      await tester.enterText(find.byType(TextField), 'Bad');
      await tester.pumpAndSettle();
      expect(find.text('Select an option from the list'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'India');
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(find.text('Select an option from the list'), findsNothing);
      await tester.tap(find.byTooltip('Clear selection'));
      await tester.pumpAndSettle();
      expect(find.text('Country is required'), findsOneWidget);
    },
  );

  testWidgets('supplied selection must match an enabled available item', (
    tester,
  ) async {
    final controller = SmartSelectController<String>('Unknown');
    final key = GlobalKey<SmartBaseShellState>();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            key: key,
            config: SmartSelectConfig<String>(
              items: const ['India', 'Canada'],
              recentItems: const ['Remote'],
              isItemEnabled: (x) => x != 'Canada',
              selectionController: controller,
              itemId: (x) => x,
              itemLabel: (x) => x,
            ),
          ),
        ),
      ),
    );
    expect(key.currentState!.validate(), isNotNull);
    controller.value = 'Canada';
    await tester.pumpAndSettle();
    expect(key.currentState!.validate(), isNotNull);
    controller.value = 'Remote';
    await tester.pumpAndSettle();
    expect(key.currentState!.validate(), isNull);
    controller.value = 'India';
    await tester.pumpAndSettle();
    expect(key.currentState!.validate(), isNull);
  });

  testWidgets('invalid initial selection fails validation', (tester) async {
    final key = GlobalKey<SmartBaseShellState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            key: key,
            config: SmartSelectConfig<String>(
              initialSelection: 'Canada',
              items: const ['Canada'],
              isItemEnabled: (_) => false,
              itemId: (x) => x,
              itemLabel: (x) => x,
            ),
          ),
        ),
      ),
    );
    expect(key.currentState!.validate(), isNotNull);
  });
  testWidgets('local match is selectable while remote search is pending', (
    tester,
  ) async {
    final pending = Completer<List<String>>();
    final key = GlobalKey<SmartBaseShellState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            key: key,
            config: SmartSelectConfig<String>(
              items: const ['Pixel 10'],
              search: (_) => pending.future,
              debounce: Duration.zero,
              itemId: (item) => item,
              itemLabel: (item) => item,
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Pixel');
    await tester.pump();
    expect(find.text('Pixel 10'), findsOneWidget);
    pending.complete(['Pixel 10', 'Pixel Buds']);
    await tester.pumpAndSettle();
    expect(find.text('Pixel 10'), findsOneWidget);
    expect(find.text('Pixel Buds'), findsOneWidget);
  });
  testWidgets('case-sensitive field can hide clear button and change choice', (
    tester,
  ) async {
    final key = GlobalKey<SmartBaseShellState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            key: key,
            config: SmartSelectConfig<String>(
              items: const ['Admin', 'Guest'],
              itemId: (role) => role,
              itemLabel: (role) => role,
              isCaseSensitive: true,
              showClearButton: false,
            ),
          ),
        ),
      ),
    );
    expect(find.byTooltip('Clear selection'), findsNothing);
    await tester.enterText(find.byType(TextField), 'admin');
    await tester.pumpAndSettle();
    expect(key.currentState!.validate(), isNotNull);
    expect(key.currentState!.value, '');
    await tester.enterText(find.byType(TextField), 'Admin');
    await tester.pumpAndSettle();
    expect(key.currentState!.validate(), isNull);
    expect(key.currentState!.value, 'Admin');
    expect(find.byTooltip('Clear selection'), findsNothing);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guest'));
    await tester.pumpAndSettle();
    expect(key.currentState!.value, 'Guest');
  });
  testWidgets('menu follows field width and configured spacing', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 520,
              child: SmartFormField(
                config: SmartSelectConfig<String>(
                  items: const ['India'],
                  itemId: (x) => x,
                  itemLabel: (x) => x,
                  menuSpacing: 12,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    final field = tester.getRect(find.byType(TextField));
    final panel = tester.getRect(find.byType(ListView));
    expect(panel.width, field.width);
    expect(panel.top - field.bottom, 12);
  });
  testWidgets('arrow toggles and tapping preserves selection until edited', (
    tester,
  ) async {
    final key = GlobalKey<SmartBaseShellState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            key: key,
            config: SmartSelectConfig<String>(
              items: const ['India', 'Japan'],
              initialSelection: 'India',
              itemId: (x) => x,
              itemLabel: (x) => x,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(key.currentState!.value, 'India');
    await tester.tap(find.byTooltip('Close options'));
    await tester.pumpAndSettle();
    expect(find.text('Japan'), findsNothing);
    await tester.tap(find.byTooltip('Open options'));
    await tester.pumpAndSettle();
    expect(find.text('Japan'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Jap');
    await tester.pumpAndSettle();
    expect(key.currentState!.value, '');
  });
  for (final input in ['Indiaa', 'India.', 'Indian', 'Ind']) {
    testWidgets('typed $input does not select India', (tester) async {
      final key = GlobalKey<SmartBaseShellState>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SmartFormField(
              key: key,
              config: SmartSelectConfig<String>(
                label: 'Country',
                isRequired: true,
                items: const ['India'],
                itemId: (item) => 'IN',
                itemLabel: (item) => item,
              ),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), input);
      await tester.pumpAndSettle();
      expect(key.currentState!.validate(), isNotNull);
      expect(key.currentState!.value, '');
    });
  }

  for (final sensitive in [false, true]) {
    testWidgets('typed label respects case sensitivity $sensitive', (
      tester,
    ) async {
      final key = GlobalKey<SmartBaseShellState>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SmartFormField(
              key: key,
              config: SmartSelectConfig<String>(
                label: 'Country',
                isRequired: true,
                items: const ['India'],
                isCaseSensitive: sensitive,
                itemId: (item) => 'IN',
                itemLabel: (item) => item,
              ),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'india');
      await tester.pumpAndSettle();
      expect(key.currentState!.validate() == null, !sensitive);
      expect(key.currentState!.value, sensitive ? '' : 'IN');
    });
  }

  testWidgets('exact label selects on blur without tapping', (tester) async {
    final key = GlobalKey<SmartBaseShellState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            key: key,
            config: SmartSelectConfig<String>(
              label: 'Country',
              items: const ['India'],
              itemId: (item) => 'IN',
              itemLabel: (item) => item,
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'India');
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(key.currentState!.value, 'IN');
  });

  testWidgets('unknown text fails even for an optional field', (tester) async {
    final key = GlobalKey<SmartBaseShellState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            key: key,
            config: SmartSelectConfig<String>(
              items: const ['India'],
              itemId: (x) => x,
              itemLabel: (x) => x,
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Indian');
    await tester.pumpAndSettle();
    expect(key.currentState!.validate(), 'Select an option from the list');
  });

  testWidgets('disabled and ambiguous exact labels require a list choice', (
    tester,
  ) async {
    final key = GlobalKey<SmartBaseShellState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            key: key,
            config: SmartSelectConfig<String>(
              items: const ['Canada', 'India-1', 'India-2'],
              itemId: (item) => item,
              itemLabel: (item) => item.startsWith('India') ? 'India' : item,
              isItemEnabled: (item) => item != 'Canada',
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Canada');
    await tester.pumpAndSettle();
    expect(key.currentState!.validate(), isNotNull);
    expect(key.currentState!.value, '');
    await tester.enterText(find.byType(TextField), 'India');
    await tester.pumpAndSettle();
    expect(key.currentState!.validate(), isNotNull);
    expect(key.currentState!.value, '');
  });

  for (final choice in ['One', 'Two', 'Three', 'Four']) {
    testWidgets('keyboard leaves room below to select $choice', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      final key = GlobalKey<SmartBaseShellState>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 650),
                  SmartFormField(
                    key: key,
                    config: SmartSelectConfig<String>(
                      items: const ['One', 'Two', 'Three', 'Four'],
                      itemId: (item) => item,
                      itemLabel: (item) => item,
                    ),
                  ),
                  const SizedBox(height: 350),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.scrollUntilVisible(
        find.byType(TextField),
        200,
        scrollable: find
            .descendant(
              of: find.byType(SingleChildScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      final field = tester.getRect(find.byType(TextField));
      for (final item in ['One', 'Two', 'Three', 'Four']) {
        expect(find.text(item).hitTestable(), findsOneWidget);
        final rect = tester.getRect(find.text(item));
        expect(rect.top, greaterThanOrEqualTo(field.bottom));
        expect(rect.bottom, lessThanOrEqualTo(500));
      }
      await tester.tap(find.text(choice));
      await tester.pumpAndSettle();
      expect(key.currentState!.value, choice);
    });
  }
  testWidgets('keyboard animation keeps editor and query stable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 400),
                SmartFormField(
                  config: SmartSelectConfig<String>(
                    items: const ['Engineering', 'Design'],
                    itemId: (x) => x,
                    itemLabel: (x) => x,
                  ),
                ),
                const SizedBox(height: 400),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.scrollUntilVisible(
      find.byType(TextField),
      200,
      scrollable: find
          .descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.enterText(find.byType(TextField), 'Eng');
    await tester.pumpAndSettle();
    final controller = tester
        .widget<TextField>(find.byType(TextField))
        .controller!;
    final observed = <String>[];
    controller.addListener(() => observed.add(controller.text));
    for (final inset in [100.0, 200.0, 300.0]) {
      tester.view.viewInsets = FakeViewPadding(bottom: inset);
      tester.binding.handleMetricsChanged();
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller,
      same(controller),
    );
    expect(controller.text, 'Eng');
    expect(observed, everyElement('Eng'));
    expect(find.text('Engineering').hitTestable(), findsOneWidget);
    expect(
      tester.getRect(find.text('Engineering')).top,
      greaterThanOrEqualTo(tester.getRect(find.byType(TextField)).bottom),
    );
  });

  testWidgets('menu closes when the field loses focus', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            config: SmartSelectConfig<String>(
              items: const ['One', 'Two'],
              itemId: (x) => x,
              itemLabel: (x) => x,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.text('One'), findsOneWidget);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(find.text('One'), findsNothing);
  });

  testWidgets('a required selection submits its ID, not typed text', (
    tester,
  ) async {
    final key = GlobalKey<SmartBaseShellState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            key: key,
            config: SmartSelectConfig<String>(
              label: 'Country',
              isRequired: true,
              items: const ['India', 'Japan'],
              itemId: (item) => item == 'India' ? 'IN' : 'JP',
              itemLabel: (item) => item,
            ),
          ),
        ),
      ),
    );
    expect(key.currentState!.validate(), isNotNull);
    await tester.enterText(find.byType(TextField), 'Ind');
    await tester.pumpAndSettle();
    expect(key.currentState!.validate(), isNotNull);
    await tester.tap(find.text('India').last);
    await tester.pumpAndSettle();
    expect(key.currentState!.validate(), isNull);
    expect(key.currentState!.value, 'IN');
    key.currentState!.reset();
    await tester.pumpAndSettle();
    expect(key.currentState!.value, '');
  });

  testWidgets('external selection controller updates and clears the field', (
    tester,
  ) async {
    final controller = SmartSelectController<String>();
    final key = GlobalKey<SmartBaseShellState>();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            key: key,
            config: SmartSelectConfig<String>(
              label: 'Shipping',
              items: const ['Standard', 'Express'],
              selectionController: controller,
              itemId: (item) => item.toLowerCase(),
              itemLabel: (item) => item,
            ),
          ),
        ),
      ),
    );
    controller.value = 'Express';
    await tester.pumpAndSettle();
    expect(key.currentState!.value, 'express');
    controller.value = null;
    await tester.pumpAndSettle();
    expect(key.currentState!.value, '');
  });

  testWidgets('newer remote result wins over slow previous request', (
    tester,
  ) async {
    final first = Completer<List<String>>();
    final second = Completer<List<String>>();
    final key = GlobalKey<SmartBaseShellState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            key: key,
            config: SmartSelectConfig<String>(
              label: 'Product',
              items: const [],
              debounce: Duration.zero,
              search: (query) => query == 'old' ? first.future : second.future,
              itemId: (item) => item,
              itemLabel: (item) => item,
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'old');
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'new');
    await tester.pump();
    second.complete(['New product']);
    await tester.pumpAndSettle();
    expect(find.text('New product'), findsOneWidget);
    first.complete(['Old product']);
    await tester.pumpAndSettle();
    expect(find.text('Old product'), findsNothing);
  });
  testWidgets(
    'recent items precede static options and duplicate IDs collapse',
    (tester) async {
      final key = GlobalKey<SmartBaseShellState>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SmartFormField(
              key: key,
              config: SmartSelectConfig<String>(
                label: 'Product',
                recentItems: const ['Pixel'],
                items: const ['Pixel', 'MacBook'],
                itemId: (item) => item,
                itemLabel: (item) => item,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(find.text('Pixel'), findsOneWidget);
      expect(find.text('MacBook'), findsOneWidget);
      await tester.tap(find.text('Pixel'));
      await tester.pumpAndSettle();
      expect(key.currentState!.value, 'Pixel');
    },
  );

  testWidgets('a disabled option cannot be selected', (tester) async {
    final key = GlobalKey<SmartBaseShellState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            key: key,
            config: SmartSelectConfig<String>(
              label: 'Country',
              isRequired: true,
              items: const ['India', 'Canada'],
              itemId: (item) => item,
              itemLabel: (item) => item,
              isItemEnabled: (item) => item != 'Canada',
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Canada'));
    await tester.pumpAndSettle();
    expect(key.currentState!.value, '');
    expect(key.currentState!.validate(), isNotNull);
  });

  testWidgets('async error and empty results are visible', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(
            config: SmartSelectConfig<String>(
              label: 'Products',
              debounce: Duration.zero,
              search: (query) async {
                if (query == 'error') throw StateError('offline');
                return [];
              },
              itemId: (item) => item,
              itemLabel: (item) => item,
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'error');
    await tester.pumpAndSettle();
    expect(find.text('Could not load suggestions'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'none');
    await tester.pumpAndSettle();
    expect(find.text('No suggestions'), findsOneWidget);
  });
  testWidgets('parent can supply a new recent list on rebuild', (tester) async {
    final recent = ValueNotifier<List<String>>(<String>[]);
    addTearDown(recent.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder<List<String>>(
            valueListenable: recent,
            builder: (context, values, child) => SmartFormField(
              config: SmartSelectConfig<String>(
                label: 'History',
                items: const [],
                recentItems: values,
                itemId: (item) => item,
                itemLabel: (item) => item,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    recent.value = ['Recent product'];
    await tester.pumpAndSettle();
    expect(find.text('Recent product'), findsOneWidget);
  });
}
