import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_food_order/data/sample_data.dart';
import 'package:mobile_food_order/main.dart';
import 'package:mobile_food_order/models/food_models.dart';
import 'package:mobile_food_order/state/app_state.dart';
import 'package:mobile_food_order/widgets/sheets/cart_sheet.dart';
import 'package:mobile_food_order/widgets/sheets/dish_sheet.dart';

void main() {
  testWidgets('landing page shows header, promos and restaurants', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const YummyApp());
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('DELIVER TO'), findsOneWidget);
    expect(find.text('What are you craving?'), findsOneWidget);
    expect(find.text('Order again'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Popular near you'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Popular near you'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Pizza Roma'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Pizza Roma'), findsWidgets);
  });

  testWidgets('cart state accumulates, tracks extras, places order and clears', (
    tester,
  ) async {
    final state = AppState();
    final dish = dishById('d1')!;
    const extra = DishExtra(label: 'Extra cheese', price: 25);

    expect(state.itemCount, 0);
    state.add(dish);
    state.add(dish, quantity: 2, extras: const [extra]);

    expect(state.itemCount, 3);
    expect(state.quantityOf(dish.id), 3);
    expect(state.subtotal, dish.price * 3 + extra.price * 2);
    expect(state.deliveryFee, 0);

    final order = state.placeOrder();
    expect(order, isNotNull);
    expect(state.itemCount, 0);
    expect(state.activeOrder?.id, order!.id);

    state.advanceActiveOrder();
    expect(state.activeOrder?.status, OrderStatus.onTheWay);

    state.advanceActiveOrder();
    expect(state.activeOrder, isNull);
    expect(state.placedPastOrders.length, 1);

    state.add(dish);
    state.remove(dish.id);
    expect(state.itemCount, 0);

    state.add(dish, quantity: 2);
    state.clearCart();
    expect(state.itemCount, 0);
    expect(state.lines, isEmpty);
  });

  testWidgets('adding a dish shows the basket bar and sheet, and checks out', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const YummyApp());
    await tester.pump(const Duration(milliseconds: 400));

    await tester.scrollUntilVisible(
      find.text('Pizza Roma'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Pizza Roma').first);
    await tester.pumpAndSettle();

    expect(find.text('Menu'), findsOneWidget);

    await tester.tap(find.text('ADD').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    expect(find.text('View your basket'), findsOneWidget);

    final context = tester.element(find.byType(Scaffold).first);
    showCartSheet(context);
    await tester.pumpAndSettle();

    expect(find.text('Your basket'), findsOneWidget);
    expect(find.text('Go to checkout'), findsOneWidget);

    await tester.tap(find.text('Go to checkout'));
    await tester.pumpAndSettle();

    expect(find.text('Order confirmed!'), findsOneWidget);
    expect(find.text('Track order'), findsOneWidget);

    await tester.tap(find.text('Track order'));
    await tester.pumpAndSettle();

    expect(find.text('Orders'), findsWidgets);
    expect(find.text('PREPARING'), findsOneWidget);
  });

  testWidgets('dish sheet preserves selected extras into basket', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const YummyApp());
    await tester.pump(const Duration(milliseconds: 400));

    final context = tester.element(find.byType(Scaffold).first);
    final dish = dishById('d2')!; // 189 baht
    showDishSheet(context, dish);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Extra cheese'));
    await tester.pumpAndSettle();
    expect(find.text('Add · ฿214'), findsOneWidget);

    await tester.tap(find.text('Add · ฿214'));
    await tester.pumpAndSettle();

    showCartSheet(context);
    await tester.pumpAndSettle();

    expect(find.text('Extra cheese (+฿25)'), findsOneWidget);
    expect(find.text('฿214'), findsWidgets);
  });

  testWidgets('Thai and Pasta categories return matching kitchens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const YummyApp());
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Thai'));
    await tester.pumpAndSettle();
    expect(find.text('Thai near you'), findsOneWidget);
    expect(find.text('Siam Kitchen'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('What are you craving?'),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Pasta'),
      120,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.right,
      ).at(1),
    );
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();
    expect(find.text('Pasta near you'), findsOneWidget);
    expect(find.text('Pizza Roma'), findsWidgets);
  });

  testWidgets('offers, saved, profile and search pages render cleanly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const YummyApp());
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Offers'));
    await tester.pumpAndSettle();
    expect(find.text('Bundles under ฿250'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('2 favourite kitchens'), findsOneWidget);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Saved addresses'), findsOneWidget);

    await tester.tap(find.text('Payment methods'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PromptPay'));
    await tester.pumpAndSettle();
    expect(find.text('PromptPay'), findsOneWidget);

    await tester.tap(find.text('Back to home feed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Search restaurants, dishes...'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thai').first);
    await tester.pumpAndSettle();
    expect(find.text('Siam Kitchen'), findsWidgets);
  });
}
