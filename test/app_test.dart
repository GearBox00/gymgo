import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymgo/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 画面が実際に描画され、主要な導線が通ることを確認する。
/// レイアウト崩れ（オーバーフロー）もここで検出できる。
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> setPhoneSize(WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  /// 目的選択を済ませてホームまで進む
  Future<void> startApp(WidgetTester tester) async {
    await setPhoneSize(tester);
    await tester.pumpWidget(const GymgoApp());
    await tester.pumpAndSettle();

    expect(find.text('目的を選ぶ'), findsOneWidget);
    await tester.tap(find.text('筋肥大').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('はじめる'));
    await tester.pumpAndSettle();
  }

  testWidgets('初回は目的選択が出て、選ぶとホームに進む', (tester) async {
    await startApp(tester);
    expect(find.text('継続状況'), findsOneWidget);
    expect(find.text('トレーニングを開始'), findsOneWidget);
  });

  testWidgets('ホームに今日のメニューと推奨重量が出ている', (tester) async {
    await startApp(tester);

    // 推奨重量の根拠を説明する文言が出ていること
    expect(find.textContaining('推定MAXから'), findsWidgets);
    // 連続記録（シードデータでは3日連続になる）
    expect(find.text('日連続'), findsOneWidget);
  });

  testWidgets('ワークアウトを開始し、セット完了でインターバルが走る', (tester) async {
    await startApp(tester);

    await tester.tap(find.text('トレーニングを開始'));
    await tester.pumpAndSettle();

    expect(find.text('セット完了'), findsOneWidget);
    expect(find.text('FORM POINT'), findsOneWidget);

    await tester.tap(find.text('セット完了'));
    await tester.pump();

    // インターバルタイマーが起動する
    expect(find.text('REST'), findsOneWidget);

    // タイマーを止めてから画面を離れる
    await tester.tap(find.text('スキップして次へ'));
    await tester.pumpAndSettle();
    expect(find.text('この種目の記録'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('続ける'));
    await tester.pumpAndSettle();
  });

  testWidgets('推定MAXを超える記録でRECORD UPDATEが出て、完了画面まで進む', (tester) async {
    await startApp(tester);

    await tester.tap(find.text('トレーニングを開始'));
    await tester.pumpAndSettle();

    // 重量を上げて、推定MAXを超える記録にする（+ は重量側が先頭）
    for (var i = 0; i < 8; i++) {
      await tester.tap(find.byIcon(Icons.add_rounded).first);
      await tester.pump();
    }

    await tester.tap(find.text('セット完了'));
    await tester.pump();

    // その場で更新を知らせる
    expect(find.text('RECORD UPDATE'), findsOneWidget);

    // インターバルを止めてから終了する
    await tester.tap(find.text('スキップして次へ'));
    await tester.pump();

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('記録して終了'));
    await tester.pumpAndSettle();

    // 完了画面：達成率・MAX更新・次回の推奨重量まで出る
    expect(find.text('WORKOUT COMPLETE'), findsOneWidget);
    expect(find.text('推定MAXの更新'), findsOneWidget);
    expect(
      find.textContaining('次回の推奨重量', findRichText: true),
      findsWidgets,
    );
  });

  testWidgets('各タブが描画できる（レイアウト崩れがない）', (tester) async {
    await startApp(tester);

    await tester.tap(find.text('メニュー').first);
    await tester.pumpAndSettle();
    expect(find.text('筋肥大向けのメニュー'), findsOneWidget);

    await tester.tap(find.text('STRENGTH').last);
    await tester.pumpAndSettle();
    expect(find.text('パワーステータス'), findsOneWidget);
    expect(find.text('この30日の成長'), findsOneWidget);

    await tester.tap(find.text('履歴').first);
    await tester.pumpAndSettle();
    expect(find.text('記録と推移'), findsOneWidget);

    await tester.tap(find.text('マイページ').first);
    await tester.pumpAndSettle();
    expect(find.text('あなたの記録'), findsOneWidget);
    expect(find.text('バッジ'), findsOneWidget);

    // 画面下部の「サンプルです」表記まで到達できること
    await tester.scrollUntilVisible(
      find.text('これは提案用のサンプルアプリです'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('これは提案用のサンプルアプリです'), findsOneWidget);
  });
}
