// =============================================================
// game_screen.dart
// マインスイーパー本体（画面・操作・タイマー・UI）。
//   ・マスをタップして開く／長押し・右クリック・旗モードで旗を立てる
//   ・地雷を踏むと負け、地雷以外を全部開けると勝ち
//   ・最初のタップで盤面を生成（初手は必ず安全）
// 計算は logic.dart、盤面の描画は board_painter.dart に分けています。
// =============================================================

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'board_painter.dart';
import 'logic.dart';
import 'models.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const Difficulty _diff = beginner; // 今回は初級固定（9×9, 地雷10）

  final Random _random = Random();

  late Board _board;
  GameState _state = GameState.ready;
  bool _generated = false; // 盤面（地雷配置）を作ったか
  bool _flagMode = false; // true なら「タップ＝旗」モード（スマホ向け）

  Timer? _timer;
  int _seconds = 0; // 経過秒

  @override
  void initState() {
    super.initState();
    // 表示用に空盤面を用意（実際の地雷は初手タップ時に置く）
    _board = Board.empty(_diff.rows, _diff.cols, _diff.mines);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startGame() {
    _board = Board.empty(_diff.rows, _diff.cols, _diff.mines);
    _state = GameState.playing;
    _generated = false;
    _flagMode = false;
    _seconds = 0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
    });
    setState(() {});
  }

  void _stopTimer() {
    _timer?.cancel();
  }

  // -----------------------------------------------------------
  // 操作：マスをタップ／旗
  // -----------------------------------------------------------
  // 画面上のタップ位置 (local) を盤面の行・列に変換する。
  // 範囲外なら null を返す。
  List<int>? _toCell(Offset local, double boardSize) {
    final cell = boardSize / _diff.cols;
    final c = (local.dx / cell).floor();
    final r = (local.dy / cell).floor();
    if (!_board.inBounds(r, c)) return null;
    return [r, c];
  }

  // 左タップ：開く（旗モード中は旗の付け外し）
  void _onTapCell(int r, int c) {
    if (_state != GameState.playing) return;

    if (_flagMode) {
      _onFlagCell(r, c);
      return;
    }

    // 初手なら、このマスを安全マスとして盤面を生成する
    if (!_generated) {
      _board = generateBoard(
        _diff.rows,
        _diff.cols,
        _diff.mines,
        _random,
        safeR: r,
        safeC: c,
      );
      _generated = true;
    }

    // 旗の付いたマスは誤操作防止のため開かない
    if (_board.flag[r][c]) return;

    final hitMine = openCell(_board, r, c);
    if (hitMine) {
      _state = GameState.lost;
      _stopTimer();
    } else if (checkWin(_board)) {
      _state = GameState.won;
      _stopTimer();
    }
    setState(() {});
  }

  // 旗の付け外し（右クリック・長押し・旗モードのタップ）
  void _onFlagCell(int r, int c) {
    if (_state != GameState.playing || !_generated) return;
    toggleFlag(_board, r, c);
    setState(() {});
  }

  // -----------------------------------------------------------
  // 画面
  // -----------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF263238),
      body: SafeArea(
        child: Column(
          children: [
            _buildStatusBar(),
            Expanded(child: Center(child: _buildBoard())),
            _buildFlagToggle(),
          ],
        ),
      ),
    );
  }

  // 上部：残り地雷数・タイマー
  Widget _buildStatusBar() {
    final remain = _diff.mines - countFlags(_board);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _info(Icons.flag, '$remain'),
          const Text('マインスイーパー',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          _info(Icons.timer, '$_seconds'),
        ],
      ),
    );
  }

  Widget _info(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.amber, size: 20),
        const SizedBox(width: 4),
        Text(text,
            style: const TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // 盤面（正方形）。タップ位置から行列を計算して操作する。
  Widget _buildBoard() {
    return AspectRatio(
      aspectRatio: 1, // 正方形（9×9）
      child: LayoutBuilder(
        builder: (context, constraints) {
          final boardSize = constraints.maxWidth;
          return Container(
            margin: const EdgeInsets.all(8),
            color: Colors.black26,
            child: GestureDetector(
              // 左タップ＝開く（または旗モード）
              onTapUp: (d) {
                final cell = _toCell(d.localPosition, boardSize);
                if (cell != null) _onTapCell(cell[0], cell[1]);
              },
              // 右クリック＝旗（PC向け）
              onSecondaryTapUp: (d) {
                final cell = _toCell(d.localPosition, boardSize);
                if (cell != null) _onFlagCell(cell[0], cell[1]);
              },
              // 長押し＝旗（スマホ向け）
              onLongPressStart: (d) {
                final cell = _toCell(d.localPosition, boardSize);
                if (cell != null) _onFlagCell(cell[0], cell[1]);
              },
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: BoardPainter(
                        board: _board,
                        reveal: _state == GameState.lost,
                      ),
                    ),
                  ),
                  if (_state == GameState.ready)
                    _buildOverlay('💣 マインスイーパー', 'Start Game'),
                  if (_state == GameState.won)
                    _buildOverlay('🎉 クリア！（$_seconds秒）', 'Restart'),
                  if (_state == GameState.lost)
                    _buildOverlay('💥 地雷を踏んだ…', 'Restart'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // 旗モードの切り替えスイッチ
  Widget _buildFlagToggle() {
    final enabled = _state == GameState.playing;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.touch_app, color: Colors.white54, size: 20),
          const SizedBox(width: 6),
          const Text('旗モード',
              style: TextStyle(color: Colors.white, fontSize: 14)),
          Switch(
            value: _flagMode,
            onChanged: enabled
                ? (v) => setState(() => _flagMode = v)
                : null,
            activeColor: Colors.amber,
          ),
          Text(_flagMode ? '🚩 旗を立てる' : '⛏ マスを開く',
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ],
      ),
    );
  }

  // スタート／リザルトのオーバーレイ
  Widget _buildOverlay(String title, String button) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.72),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                child: Text(button),
              ),
              const SizedBox(height: 12),
              const Text('タップで開く / 右クリック・長押し・旗モードで旗',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white60, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
