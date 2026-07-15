// ロジック（logic.dart）の自動テストです。
// Flutter に依存しない純粋関数なので、盤面処理が正しいかを直接確認できます。

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:minesweeper/game/logic.dart';
import 'package:minesweeper/game/models.dart';

void main() {
  group('盤面生成', () {
    test('地雷がちょうど指定数だけ置かれる', () {
      final board = generateBoard(9, 9, 10, Random(1), safeR: 4, safeC: 4);
      int mines = 0;
      for (int r = 0; r < 9; r++) {
        for (int c = 0; c < 9; c++) {
          if (board.mine[r][c]) mines++;
        }
      }
      expect(mines, 10);
    });

    test('最初のマスとその周囲には地雷がない', () {
      final board = generateBoard(9, 9, 10, Random(2), safeR: 4, safeC: 4);
      for (int dr = -1; dr <= 1; dr++) {
        for (int dc = -1; dc <= 1; dc++) {
          expect(board.mine[4 + dr][4 + dc], isFalse);
        }
      }
    });
  });

  group('周囲地雷数', () {
    test('隣接する地雷を正しく数える', () {
      final board = Board.empty(3, 3, 2);
      board.mine[0][0] = true;
      board.mine[0][1] = true;
      // 中央(1,1)の周囲には地雷が2つ
      expect(countAdjacentMines(board, 1, 1), 2);
      // 角(2,2)の周囲には地雷なし
      expect(countAdjacentMines(board, 2, 2), 0);
    });
  });

  group('マスを開く（flood fill）', () {
    test('周囲に地雷がないと連鎖して大きく開く', () {
      // 3×3で地雷を1つだけ角に置く → 反対の角を開くと広く開く
      final board = Board.empty(3, 3, 1);
      board.mine[0][0] = true;
      for (int r = 0; r < 3; r++) {
        for (int c = 0; c < 3; c++) {
          board.count[r][c] = countAdjacentMines(board, r, c);
        }
      }
      final hit = openCell(board, 2, 2);
      expect(hit, isFalse);
      // 地雷以外の8マスが開く
      int opened = 0;
      for (int r = 0; r < 3; r++) {
        for (int c = 0; c < 3; c++) {
          if (board.open[r][c]) opened++;
        }
      }
      expect(opened, 8);
      expect(board.open[0][0], isFalse); // 地雷は開かない
    });

    test('地雷を開くと true（負け）', () {
      final board = Board.empty(2, 2, 1);
      board.mine[0][0] = true;
      expect(openCell(board, 0, 0), isTrue);
    });
  });

  group('旗と勝敗', () {
    test('旗の付け外しができ、開いたマスには付かない', () {
      final board = Board.empty(2, 2, 0);
      toggleFlag(board, 0, 0);
      expect(board.flag[0][0], isTrue);
      toggleFlag(board, 0, 0);
      expect(board.flag[0][0], isFalse);

      board.open[1][1] = true;
      toggleFlag(board, 1, 1);
      expect(board.flag[1][1], isFalse); // 開いたマスは旗不可
    });

    test('地雷以外を全部開けると勝ち', () {
      final board = Board.empty(2, 2, 1);
      board.mine[0][0] = true;
      expect(checkWin(board), isFalse);
      board.open[0][1] = true;
      board.open[1][0] = true;
      board.open[1][1] = true;
      expect(checkWin(board), isTrue);
    });
  });
}
