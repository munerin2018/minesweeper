// =============================================================
// logic.dart
// マインスイーパーの計算部分（純粋なロジック）。
//   ・地雷の配置と周囲数の計算（盤面生成）
//   ・マスを開く（0なら連鎖して開く＝flood fill）
//   ・勝敗判定や旗の数え上げ
// Flutter に依存しないので、test/logic_test.dart で検証できます。
// =============================================================

import 'dart:math';

import 'models.dart';

// 周囲8方向のオフセット（左上から時計回りでなくてもよい）
const List<List<int>> _around = [
  [-1, -1], [-1, 0], [-1, 1],
  [0, -1], [0, 1],
  [1, -1], [1, 0], [1, 1],
];

// 盤面を生成する。
// 最初にクリックしたマス (safeR,safeC) とその周囲には地雷を置かない。
// こうすると初手で必ず安全に開けて、ある程度開放が広がる。
Board generateBoard(
  int rows,
  int cols,
  int mineCount,
  Random random, {
  required int safeR,
  required int safeC,
}) {
  final board = Board.empty(rows, cols, mineCount);

  // 地雷を置ける候補マスを集める（安全マスとその周囲は除外）
  final candidates = <List<int>>[];
  for (int r = 0; r < rows; r++) {
    for (int c = 0; c < cols; c++) {
      final isSafe = (r - safeR).abs() <= 1 && (c - safeC).abs() <= 1;
      if (!isSafe) candidates.add([r, c]);
    }
  }

  // 候補をシャッフルして先頭から mineCount 個に地雷を置く
  candidates.shuffle(random);
  final placeCount = min(mineCount, candidates.length);
  for (int i = 0; i < placeCount; i++) {
    final r = candidates[i][0];
    final c = candidates[i][1];
    board.mine[r][c] = true;
  }

  // 各マスの周囲地雷数を数える
  _fillCounts(board);
  return board;
}

// 全マスについて周囲の地雷数を数えて count に入れる
void _fillCounts(Board board) {
  for (int r = 0; r < board.rows; r++) {
    for (int c = 0; c < board.cols; c++) {
      board.count[r][c] = countAdjacentMines(board, r, c);
    }
  }
}

// (r,c) の周囲8マスにある地雷の数を返す
int countAdjacentMines(Board board, int r, int c) {
  int n = 0;
  for (final d in _around) {
    final nr = r + d[0];
    final nc = c + d[1];
    if (board.inBounds(nr, nc) && board.mine[nr][nc]) n++;
  }
  return n;
}

// マスを開く。0（周囲に地雷なし）なら周囲も連鎖して開く（flood fill）。
// 旗の立ったマスや、すでに開いたマスは何もしない。
// 戻り値：地雷を開いてしまったら true（＝負け）。
bool openCell(Board board, int r, int c) {
  if (!board.inBounds(r, c)) return false;
  if (board.open[r][c] || board.flag[r][c]) return false;

  board.open[r][c] = true;

  // 地雷を踏んだら即終了
  if (board.mine[r][c]) return true;

  // 周囲に地雷がなければ、周囲のマスも自動で開く（再帰）
  if (board.count[r][c] == 0) {
    for (final d in _around) {
      openCell(board, r + d[0], c + d[1]);
    }
  }
  return false;
}

// 旗の付け外しを切り替える（開いているマスには付けられない）。
void toggleFlag(Board board, int r, int c) {
  if (!board.inBounds(r, c)) return;
  if (board.open[r][c]) return;
  board.flag[r][c] = !board.flag[r][c];
}

// 勝利判定：地雷以外のマスがすべて開いていれば勝ち。
bool checkWin(Board board) {
  for (int r = 0; r < board.rows; r++) {
    for (int c = 0; c < board.cols; c++) {
      // 地雷でないのに閉じているマスが残っていればまだ勝ちではない
      if (!board.mine[r][c] && !board.open[r][c]) return false;
    }
  }
  return true;
}

// 立っている旗の数を数える（残り地雷数の表示に使う）。
int countFlags(Board board) {
  int n = 0;
  for (int r = 0; r < board.rows; r++) {
    for (int c = 0; c < board.cols; c++) {
      if (board.flag[r][c]) n++;
    }
  }
  return n;
}
