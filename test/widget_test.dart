// 開始画面が表示されることを確認する簡単なテストです。

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:minesweeper/main.dart';

void main() {
  testWidgets('開始画面にStartボタンが出る', (WidgetTester tester) async {
    await tester.pumpWidget(const MinesweeperApp());
    await tester.pump();

    expect(find.text('Start Game'), findsOneWidget);

    // タイマーが残らないように最後に空フレームを流す
    await tester.pumpWidget(const SizedBox());
  });
}
