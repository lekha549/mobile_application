import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocka/app.dart';
import 'package:stocka/data/seed_data.dart';
import 'package:stocka/data/stocka_controller.dart';
import 'package:stocka/data/storage_repository.dart';
import 'package:stocka/models/supply_item.dart';
import 'package:stocka/models/user_account.dart';

void main() {
  Future<StockaController> createController({
    bool onboardingComplete = true,
    bool signedIn = true,
  }) async {
    final repo = InMemoryStorageRepository();
    final controller = StockaController(repo);
    await controller.initialize(now: DateTime(2026, 6, 15));
    if (onboardingComplete) {
      await controller.completeOnboarding();
    }
    if (signedIn) {
      await controller.signUp(
        fullName: 'Maya Lin',
        email: 'maya@stocka.org',
        password: 'password123',
        role: UserRole.coordinator,
        organizationName: 'Oakridge Hub',
      );
    }
    return controller;
  }

  testWidgets('walks through onboarding and opens auth screen', (tester) async {
    final controller = await createController(
      onboardingComplete: false,
      signedIn: false,
    );
    await tester.pumpWidget(StockaApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('WELCOME TO STOCKA'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('BEFORE AN INCIDENT'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('DURING AN INCIDENT'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('CLEAR STATUS ANYTIME'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(controller.hasCompletedOnboarding, isTrue);
    expect(find.text('Create your Stocka account'), findsOneWidget);
    expect(find.text('Community Member'), findsOneWidget);
    expect(find.text('Organization'), findsOneWidget);
    expect(find.text('Coordinator'), findsOneWidget);
  });

  testWidgets('skip button completes onboarding immediately', (tester) async {
    final controller = await createController(
      onboardingComplete: false,
      signedIn: false,
    );
    await tester.pumpWidget(StockaApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(controller.hasCompletedOnboarding, isTrue);
    expect(find.text('Create your Stocka account'), findsOneWidget);
  });

  testWidgets('creates organization account, signs out, and signs back in',
      (tester) async {
    final controller = await createController(signedIn: false);
    await tester.pumpWidget(StockaApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Organization'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contact person name *'),
      'Alex Chen',
    );
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Organization name * (or use code)',
      ),
      'Metro Relief',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email address *'),
      'alex@metrorelief.org',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password *'),
      'secure123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm password *'),
      'secure123',
    );

    final createBtn = find.text('Create Organization Account');
    await tester.ensureVisible(createBtn);
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    expect(controller.isSignedIn, isTrue);
    expect(find.text('Signed in as Alex Chen'), findsOneWidget);
    expect(find.text('Organization • Metro Relief'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();

    expect(controller.isSignedIn, isFalse);
    expect(find.text('Sign in to Stocka'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email address *'),
      'alex@metrorelief.org',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password *'),
      'wrongpass',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Incorrect password'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password *'),
      'secure123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(controller.isSignedIn, isTrue);
    expect(find.text('Stocka Status'), findsOneWidget);
  });

  testWidgets('navigates across all four Stocka tabs', (tester) async {
    final controller = await createController();
    await tester.pumpWidget(StockaApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Stocka Status'), findsOneWidget);
    expect(find.text('Community Readiness'), findsOneWidget);

    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();
    expect(find.text('Supply Inventory'), findsOneWidget);
    expect(find.text('Drinking Water (5L Jerrycans)'), findsOneWidget);

    await tester.tap(find.text('Guidance'));
    await tester.pumpAndSettle();
    expect(find.text('Safety Guidance'), findsOneWidget);
    expect(find.text('Monthly Supply Audit & Rotation'), findsOneWidget);

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Activity Log'), findsOneWidget);
  });

  testWidgets('validates empty supply name on Add Supply form', (tester) async {
    final controller = await createController();
    await tester.pumpWidget(StockaApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Supply'));
    await tester.pumpAndSettle();

    final formListScrollable = find.descendant(
      of: find.byType(Form),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Add to Inventory'),
      200,
      scrollable: formListScrollable.first,
    );
    await tester.tap(find.text('Add to Inventory'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Enter a supply name.'),
      -200,
      scrollable: formListScrollable.first,
    );
    expect(find.text('Enter a supply name.'), findsOneWidget);
  });

  testWidgets('switches between light and dark theme mode', (tester) async {
    final controller = await createController();
    await tester.pumpWidget(StockaApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(controller.themeMode, ThemeMode.dark);
  });

  testWidgets('creates an organization and joins demo org by invite code',
      (tester) async {
    final controller = await createController(signedIn: false);
    await controller.signUp(
      fullName: 'Taylor Brooks',
      email: 'taylor@community.org',
      password: 'password123',
      role: UserRole.member,
    );

    await tester.pumpWidget(StockaApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Join Org'), findsOneWidget);
    await tester.tap(find.text('Join Org'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Organization name *'),
      'Eastside Mutual Aid',
    );
    await tester.tap(find.text('Create & Generate Code'));
    await tester.pumpAndSettle();

    expect(find.text('Eastside Mutual Aid'), findsOneWidget);
    expect(find.text('Invitation Code'), findsOneWidget);
    expect(find.text('Copy Code'), findsOneWidget);

    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tester.scrollUntilVisible(
      find.text('Create or Join Another Organization'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Create or Join Another Organization'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Join with Code'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Invitation code *'),
      SeedData.demoInviteCode,
    );
    await tester.tap(find.text('Join Organization'));
    await tester.pumpAndSettle();

    expect(find.text('Oakridge Community Relief'), findsOneWidget);
    expect(find.text(SeedData.demoInviteCode), findsOneWidget);
  });

  testWidgets('home dashboard displays 4 KPIs and updates active incidents',
      (tester) async {
    final controller = await createController();
    await tester.pumpWidget(StockaApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Home Dashboard'), findsOneWidget);
    expect(find.text('Total Supplies'), findsOneWidget);
    expect(find.text('Low Stock Items'), findsOneWidget);
    expect(find.text('Expiring Items'), findsOneWidget);
    expect(find.text('Active Incidents'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('Report'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Incident title *'),
      'Storm Drain Overflow',
    );
    await tester.tap(find.text('Save Incident'));
    await tester.pumpAndSettle();

    expect(controller.activeIncidentCount, 2);
    expect(find.text('Storm Drain Overflow'), findsOneWidget);
  });

  testWidgets('inventory screen supports search, status filter, and sorting',
      (tester) async {
    final controller = await createController();
    await tester.pumpWidget(StockaApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Showing 11 of 11 supplies'), findsOneWidget);

    await tester.tap(find.byTooltip('Sort supplies'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quantity (High → Low)'));
    await tester.pumpAndSettle();
    expect(find.text('Sort: Quantity (High → Low)'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'aa alkaline');
    await tester.pumpAndSettle();
    expect(find.textContaining('Showing 1 of 11 supplies'), findsOneWidget);
    expect(find.text('AA Alkaline Batteries'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Showing 11 of 11 supplies'), findsOneWidget);
  });

  testWidgets('adds a supply with name, category, qty, unit, storage, location, and notes',
      (tester) async {
    final controller = await createController();
    await tester.pumpWidget(StockaApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Supply'));
    await tester.pumpAndSettle();

    for (final label in [
      'Food',
      'Water',
      'Medicine',
      'Hygiene',
      'Shelter',
      'Equipment',
    ]) {
      expect(find.widgetWithText(ChoiceChip, label), findsOneWidget);
    }

    final formScrollable = find.descendant(
      of: find.byType(Form),
      matching: find.byType(Scrollable),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Supply name *'),
      'Emergency Blankets',
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'First Aid'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Quantity *'),
      '15',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Unit *'),
      'packs',
    );

    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Storage'),
      150,
      scrollable: formScrollable.first,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Storage'),
      'Crate 3',
    );

    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Location'),
      150,
      scrollable: formScrollable.first,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'West Shelter',
    );

    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Safety / handling notes'),
      150,
      scrollable: formScrollable.first,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Safety / handling notes'),
      'Keep dry and sealed',
    );

    final submitBtn = find.text('Add to Inventory');
    await tester.drag(formScrollable.first, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    final added = controller.items.firstWhere(
      (i) => i.name == 'Emergency Blankets',
    );
    expect(added.category, SupplyCategory.firstAid);
    expect(added.quantity, 15);
    expect(added.unit, 'packs');
    expect(added.storage, 'Crate 3');
    expect(added.location, 'West Shelter');
    expect(added.notes, 'Keep dry and sealed');
  });

  testWidgets(
      'item detail screen updates current quantity on receive, use, and move',
      (tester) async {
    final controller = await createController();
    await tester.pumpWidget(StockaApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();

    final waterCard = find.text('Drinking Water (5L Jerrycans)');
    await tester.scrollUntilVisible(
      waterCard,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(waterCard);
    await tester.pumpAndSettle();
    await tester.tap(waterCard);
    await tester.pumpAndSettle();

    expect(find.text('Supply Detail'), findsOneWidget);
    expect(find.text('CURRENT QUANTITY'), findsOneWidget);
    expect(find.text('28'), findsOneWidget);

    // Receive 5 liters -> 33 liters
    await tester.tap(find.widgetWithText(FilledButton, 'Receive'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Quantity (liters) *'),
      '5',
    );
    await tester.pumpAndSettle();
    expect(find.text('New quantity: 33 liters'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Receive').last);
    await tester.pumpAndSettle();
    expect(find.text('33'), findsOneWidget);

    // Use 3 liters -> 30 liters
    await tester.tap(find.widgetWithText(OutlinedButton, 'Use'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Quantity (liters) *'),
      '3',
    );
    await tester.pumpAndSettle();
    expect(find.text('New quantity: 30 liters'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Record use'));
    await tester.pumpAndSettle();
    expect(find.text('30'), findsOneWidget);

    // Move 4 liters to a new location -> 26 liters remaining on hand
    await tester.tap(find.widgetWithText(OutlinedButton, 'Move'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'New location'),
      'South Annex',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Quantity to move (liters)'),
      '4',
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Current quantity here after move: 26 liters'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Move'));
    await tester.pumpAndSettle();
    expect(find.text('26'), findsOneWidget);

    // Filter history to Moved entries only
    final historyHeading = find.text('Quantity & Movement History');
    await tester.scrollUntilVisible(
      historyHeading,
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Qty 26 liters'), findsOneWidget);

    final movedChip = find.widgetWithText(ChoiceChip, 'Moved');
    await tester.ensureVisible(movedChip);
    await tester.tap(movedChip);
    await tester.pumpAndSettle();
    expect(find.textContaining('South Annex'), findsWidgets);
  });

  testWidgets(
      'edit supply form adjusts quantity for received, used, and moved modes',
      (tester) async {
    final controller = await createController();
    await tester.pumpWidget(StockaApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();

    final waterCard = find.text('Drinking Water (5L Jerrycans)');
    await tester.scrollUntilVisible(
      waterCard,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(waterCard);
    await tester.pumpAndSettle();
    await tester.tap(waterCard);
    await tester.pumpAndSettle();

    // Open Edit Supply -> Received +4 (28 -> 32)
    await tester.tap(find.byTooltip('Edit record'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Supply'), findsOneWidget);
    expect(find.text('Quantity Adjustment'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Received'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Quantity received (liters)'),
      '4',
    );
    await tester.pumpAndSettle();
    expect(find.text('New quantity: 28 + 4 = 32 liters'), findsOneWidget);
    final saveBtn = find.text('Save Changes');
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(find.text('32'), findsOneWidget);

    // Open Edit Supply -> Used -5 (32 -> 27)
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tester.tap(find.byTooltip('Edit record'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Used'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Quantity used (liters)'),
      '5',
    );
    await tester.pumpAndSettle();
    expect(find.text('New quantity: 32 − 5 = 27 liters'), findsOneWidget);
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(find.text('27'), findsOneWidget);

    // Open Edit Supply -> Moved all to East Annex (quantity stays 27)
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tester.tap(find.byTooltip('Edit record'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Moved'));
    await tester.pumpAndSettle();
    final locationField = find.widgetWithText(
      TextFormField,
      'Destination location',
    );
    await tester.ensureVisible(locationField);
    await tester.enterText(locationField, 'East Annex');
    await tester.pumpAndSettle();
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(find.text('27'), findsOneWidget);
    expect(find.textContaining('East Annex'), findsWidgets);
    expect(
      controller.findItemById('item-water-01')!.location,
      'East Annex',
    );
  });
}
