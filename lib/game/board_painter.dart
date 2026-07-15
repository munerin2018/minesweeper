// =============================================================
// board_painter.dart
// 盤面の描画担当（CustomPainter）。
//   ・閉じたマス（盛り上がった灰色）／開いたマス（平らな薄灰）
//   ・数字（周囲の地雷数。数ごとに色分け）
//   ・旗／地雷
// ロジックは持たず「描くだけ」に徹しています。
// マスのタップ判定（座標→行列）は game_screen.dart 側で行います。
// =============================================================

import 'package:flutter/material.dart';

import 'models.dart';

class BoardPainter extends CustomPainter {
  final Board board;
  final bool reveal; // 負け時に地雷を見せるか

  BoardPainter({required this.board, this.reveal = false});

  // 数字ごとの色（1=青, 2=緑, 3=赤 … 見やすい定番配色）
  static const Map<int, Color> _numberColors = {
    1: Color(0xFF1976D2),
    2: Color(0xFF388E3C),
    3: Color(0xFFD32F2F),
    4: Color(0xFF512DA8),
    5: Color(0xFF8D4E00),
    6: Color(0xFF0097A7),
    7: Color(0xFF424242),
    8: Color(0xFF757575),
  };

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / board.cols; // 1マスの辺の長さ

    for (int r = 0; r < board.rows; r++) {
      for (int c = 0; c < board.cols; c++) {
        final rect = Rect.fromLTWH(c * cell, r * cell, cell, cell);
        _drawCell(canvas, rect, r, c, cell);
      }
    }
  }

  // 1マスを描く
  void _drawCell(Canvas canvas, Rect rect, int r, int c, double cell) {
    final isOpen = board.open[r][c];
    final isMine = board.mine[r][c];
    final isFlag = board.flag[r][c];

    if (isOpen || (reveal && isMine)) {
      // 開いた（または地雷公開）マス：平らな薄い灰色
      canvas.drawRect(rect, Paint()..color = const Color(0xFFD6D6D6));
      _drawGrid(canvas, rect);

      if (isMine) {
        _drawMine(canvas, rect, cell);
      } else if (board.count[r][c] > 0) {
        _drawNumber(canvas, rect, board.count[r][c], cell);
      }
    } else {
      // 閉じたマス：盛り上がった灰色（簡単な立体感）
      canvas.drawRect(rect, Paint()..color = const Color(0xFF9E9E9E));
      _drawBevel(canvas, rect);
      if (isFlag) _drawFlag(canvas, rect, cell);
    }
  }

  // 開いたマスの薄い枠線
  void _drawGrid(Canvas canvas, Rect rect) {
    canvas.drawRect(
      rect,
      Paint()
        ..color = const Color(0xFFB0B0B0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  // 閉じたマスの立体感（上＆左を明るく、下＆右を暗く）
  void _drawBevel(Canvas canvas, Rect rect) {
    final light = Paint()
      ..color = Colors.white70
      ..strokeWidth = 2;
    final dark = Paint()
      ..color = Colors.black38
      ..strokeWidth = 2;
    canvas.drawLine(rect.topLeft, rect.topRight, light);
    canvas.drawLine(rect.topLeft, rect.bottomLeft, light);
    canvas.drawLine(rect.bottomLeft, rect.bottomRight, dark);
    canvas.drawLine(rect.topRight, rect.bottomRight, dark);
  }

  // 数字を中央に描く
  void _drawNumber(Canvas canvas, Rect rect, int n, double cell) {
    final tp = TextPainter(
      text: TextSpan(
        text: '$n',
        style: TextStyle(
          color: _numberColors[n] ?? Colors.black,
          fontSize: cell * 0.6,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, rect.center - Offset(tp.width / 2, tp.height / 2));
  }

  // 地雷（黒い丸）を描く
  void _drawMine(Canvas canvas, Rect rect, double cell) {
    canvas.drawCircle(rect.center, cell * 0.28, Paint()..color = Colors.black);
  }

  // 旗（赤い三角＋棒）を描く
  void _drawFlag(Canvas canvas, Rect rect, double cell) {
    final cx = rect.center.dx;
    final cy = rect.center.dy;
    final pole = Paint()
      ..color = Colors.black
      ..strokeWidth = 2;
    // 棒
    canvas.drawLine(
        Offset(cx, cy - cell * 0.25), Offset(cx, cy + cell * 0.25), pole);
    // 旗（三角）
    final path = Path()
      ..moveTo(cx, cy - cell * 0.25)
      ..lineTo(cx - cell * 0.22, cy - cell * 0.1)
      ..lineTo(cx, cy + cell * 0.02)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFD32F2F));
  }

  @override
  bool shouldRepaint(covariant BoardPainter oldDelegate) => true;
}
