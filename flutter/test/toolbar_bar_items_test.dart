import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hbb/desktop/widgets/toolbar_bar_items.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
      home: Scaffold(body: Align(alignment: Alignment.topCenter, child: child)),
    );

Widget _menu(String label, List<Widget> children) => BarMenu(
      icon: Icons.speed,
      label: label,
      tooltip: label,
      showLabel: true,
      children: children,
    );

void main() {
  group('ImageChoice', () {
    ImageChoice read(String? mode,
            {int? quality, String? fps, bool limited = false}) =>
        ImageChoice.read(
            mode: mode, customQuality: quality, customFps: fps, limited: limited);

    test('custom mode keeps the saved quality and FPS', () {
      final image = read('custom', quality: 150, fps: '120');
      expect(image.quality, ImageChoice.ultra);
      expect(image.fps, 120);
      expect(image.isPresetQuality, isTrue);
    });

    test('preset modes run at 30 FPS whatever was saved', () {
      for (final mode in ['best', 'balanced', 'low', null]) {
        expect(read(mode, quality: 50, fps: '120').fps, 30);
      }
      expect(read('best').quality, ImageChoice.ultra);
      expect(read('low').quality, ImageChoice.fluid);
      expect(read('balanced').isPresetQuality, isFalse);
    });

    test('a relayed session shows what it really gets', () {
      final image = read('custom', quality: 150, fps: '120', limited: true);
      expect(image.fps, 30);
      expect(image.quality, ImageChoice.fluid);
      expect(image.allowsFps(60), isFalse);
      expect(image.allowsFps(30), isTrue);
      expect(image.allowsQuality(ImageChoice.ultra), isFalse);
      expect(image.allowsQuality(ImageChoice.high), isTrue);
    });

    test('a damaged FPS value falls back to the default', () {
      expect(read('custom', quality: 50, fps: 'x').fps, 30);
      expect(read('custom', quality: 50).fps, 30);
    });
  });

  testWidgets('choosing an item reports it and closes the menu',
      (tester) async {
    var chosen = 0;
    await tester.pumpWidget(_app(_menu('120 FPS', [
      for (final fps in ImageChoice.fpsChoices)
        BarChoice(
          title: '$fps FPS.',
          selected: fps == 120,
          onPressed: () => chosen = fps,
        ),
    ])));
    expect(find.text('60 FPS.'), findsNothing);
    await tester.tap(find.text('120 FPS'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    await tester.tap(find.text('60 FPS.'));
    await tester.pumpAndSettle();
    expect(chosen, 60);
    expect(find.text('60 FPS.'), findsNothing);
  });

  testWidgets('a disabled choice does nothing', (tester) async {
    await tester.pumpWidget(_app(_menu('FPS', [
      const BarChoice(title: '90 FPS', selected: false, onPressed: null),
    ])));
    await tester.tap(find.text('FPS'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('90 FPS'));
    await tester.pumpAndSettle();
    expect(find.text('90 FPS'), findsOneWidget);
  });

  testWidgets('one press moves from an open menu to another', (tester) async {
    await tester.pumpWidget(_app(Row(mainAxisSize: MainAxisSize.min, children: [
      _menu('Uno', const [BarNote('contenido uno')]),
      _menu('Dos', const [BarNote('contenido dos')]),
    ])));
    await tester.tap(find.text('Uno'));
    await tester.pumpAndSettle();
    expect(find.text('contenido uno'), findsOneWidget);
    await tester.tap(find.text('Dos'));
    await tester.pumpAndSettle();
    expect(find.text('contenido uno'), findsNothing);
    expect(find.text('contenido dos'), findsOneWidget);
  });

  testWidgets('a button acts on release, without waiting for another frame',
      (tester) async {
    var pressed = 0;
    await tester.pumpWidget(_app(BarButton(
      icon: Icons.link_off,
      tooltip: 'Desconectar',
      danger: true,
      onPressed: () => pressed++,
    )));
    final gesture = await tester.startGesture(
        tester.getCenter(find.byType(BarButton)),
        kind: PointerDeviceKind.mouse);
    await gesture.up();
    expect(pressed, 1);
  });

  testWidgets('a button does not take the keyboard focus', (tester) async {
    final remote = FocusNode();
    addTearDown(remote.dispose);
    await tester.pumpWidget(_app(Column(children: [
      Focus(focusNode: remote, autofocus: true, child: const Text('remoto')),
      BarButton(icon: Icons.lock_outline, tooltip: 'x', onPressed: () {}),
    ])));
    await tester.pumpAndSettle();
    expect(remote.hasFocus, isTrue);
    await tester.tap(find.byType(BarButton));
    await tester.pumpAndSettle();
    expect(remote.hasFocus, isTrue);
  });
}
