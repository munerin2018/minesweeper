// =============================================================
// models.dart
// マインスイーパーのデータと固定値。
//   ・盤面生成／開放／勝敗判定 は logic.dart
//   ・画面（操作・タイマー・UI）は game_screen.dart
//   ・盤面の描画は board_painter.dart
// に分けています。
// =============================================================

// ゲームの進行状態
//   ready   … 開始前（スタート画面）
//   playing … プレイ中
//   won     … 地雷以外を全部開けた（勝ち）
//   lost    … 地雷を踏んだ（負け）
enum GameState { ready, playing, won, lost }

// 難易度（盤面サイズと地雷数）。今回は初級1種類を使う。
class Difficulty {
  final int rows;
  final int cols;
  final int mines;
  const Difficulty(this.rows, this.cols, this.mines);
}

// 初級：9×9、地雷10個
const Difficulty beginner = Difficulty(9, 9, 10);

// 盤面データ。2次元配列で各マスの状態を持つ。
//   mine  … 地雷があるか
//   open  … 開いているか
//   flag  … 旗が立っているか
//   count … 周囲8マスの地雷数（0〜8）
class Board {
  final int rows;
  final int cols;
  final int mineCount;
  final List<List<bool>> mine;
  final List<List<bool>> open;
  final List<List<bool>> flag;
  final List<List<int>> count;

  Board({
    required this.rows,
    required this.cols,
    required this.mineCount,
    required this.mine,
    required this.open,
    required this.flag,
    required this.count,
  });

  // 全マス閉じた空の盤面を作る（地雷はまだ置かない）。
  factory Board.empty(int rows, int cols, int mineCount) {
    List<List<T>> grid<T>(T value) =>
        List.generate(rows, (_) => List.filled(cols, value));
    return Board(
      rows: rows,
      cols: cols,
      mineCount: mineCount,
      mine: grid<bool>(false),
      open: grid<bool>(false),
      flag: grid<bool>(false),
      count: grid<int>(0),
    );
  }

  // (r,c) が盤内かどうか
  bool inBounds(int r, int c) => r >= 0 && r < rows && c >= 0 && c < cols;
}
