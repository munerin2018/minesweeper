# タスク管理：マインスイーパー

## 完了
- [x] データ定義（盤面・難易度・状態）（models.dart）
- [x] 純粋ロジック（盤面生成・周囲数・flood fill・勝敗・旗）（logic.dart）
- [x] 盤面描画（board_painter.dart）
- [x] ゲーム進行・操作・タイマー・UI（game_screen.dart）
- [x] エントリポイント（main.dart）
- [x] 自動テスト（logic_test.dart / widget_test.dart）
- [x] 起動バッチ（run.bat）
- [x] flutter analyze / test / build web 確認

## 今後の拡張候補
- [ ] 難易度選択（中級16×16/40・上級30×16/99）
- [ ] 数字マスのダブルクリックで周囲一括オープン（コード）
- [ ] 効果音（開く・旗・爆発のビープ音）
- [ ] ベストタイム保存
- [ ] 初回起動時の操作チュートリアル
