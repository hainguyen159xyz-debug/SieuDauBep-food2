// lib/screens/game_screen.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

// Import tất cả các phần đã tách
import 'package:flutter_application_2/game_constants.dart';
import 'package:flutter_application_2/models/mood.dart';
import 'package:flutter_application_2/models/recipe.dart';
import 'package:flutter_application_2/services/audio_service.dart';
import 'package:flutter_application_2/services/score_service.dart';
import 'package:flutter_application_2/widgets/game/customer_card.dart';
import 'package:flutter_application_2/widgets/game/game_stats_bar.dart';
import 'package:flutter_application_2/widgets/game/ingredient_panel.dart';
import 'package:flutter_application_2/widgets/game/kitchen_panel.dart';
// Đổi tên package "flutter_application_2" nếu cần

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  // --- Services ---
  // Khởi tạo các service
  final AudioService _audioService = AudioService();
  final ScoreService _scoreService = ScoreService();

  // --- Game State ---
  // Các biến trạng thái của game
  final Random _rand = Random();
  Recipe? _currentRecipe;
  final List<String> _picked = [];
  int _score = 0;
  Mood _customerMood = Mood.normal;
  Timer? _orderTimer;
  int _timeLeft = 0;
  bool _isCooking = false;
  double _cookProgress = 0.0;
  Timer? _cookProgressTimer;

  // --- Lifecycle Methods ---
  @override
  void initState() {
    super.initState();
    _spawnNextOrder();
    _audioService.playBackgroundMusic(); // Gọi service
  }

  @override
  void dispose() {
    // Dọn dẹp timer
    _orderTimer?.cancel();
    _cookProgressTimer?.cancel();
    // Dọn dẹp service
    _audioService.dispose();
    // Tự động lưu điểm khi thoát
    _scoreService.saveScore(_score);
    super.dispose();
  }

  // --- Game Logic Methods ---

  void _spawnNextOrder() {
    _orderTimer?.cancel();
    _cookProgressTimer?.cancel();
    setState(() {
      _isCooking = false;
      _cookProgress = 0.0;
      _picked.clear();
      _customerMood = Mood.normal;
      _currentRecipe = recipesPool[_rand.nextInt(recipesPool.length)];
      _timeLeft = _currentRecipe!.cookTime.inSeconds + 20;
    });

    _orderTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        _timeLeft--;
        if (_timeLeft <= 0) {
          t.cancel();
          _onOrderTimeout();
        }
      });
    });
  }

  void _onOrderTimeout() {
    if (_isCooking) return;
    setState(() {
      _customerMood = Mood.angry;
      _score -= 10;
    });

    // Kiểm tra mounted trước khi dùng context
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Khách bỏ đi vì quá lâu! -10 điểm')),
      );
    }
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      _spawnNextOrder();
    });
  }

  void _togglePick(String ing) {
    if (_isCooking) return;
    setState(() {
      if (_picked.contains(ing)) {
        _picked.remove(ing);
      } else {
        _picked.add(ing);
      }
    });
  }

  int _evaluateSelection() {
    if (_currentRecipe == null) return 2;
    final required = Set<String>.from(_currentRecipe!.ingredients);
    final pickedSet = Set<String>.from(_picked);
    if (pickedSet.containsAll(required) && pickedSet.length == required.length)
      return 0; // Hoàn hảo
    if (pickedSet.intersection(required).isNotEmpty &&
        pickedSet.difference(required).isEmpty)
      return 1; // Một phần
    return 2; // Sai
  }

  Future<void> _onCookPressed() async {
    if (_currentRecipe == null || _isCooking) return;

    setState(() {
      _isCooking = true;
      _cookProgress = 0.0;
    });

    // Timer cho thanh tiến trình
    final totalMs = _currentRecipe!.cookTime.inMilliseconds;
    const tickMs = 80;
    int elapsed = 0;
    _cookProgressTimer?.cancel();
    _cookProgressTimer = Timer.periodic(Duration(milliseconds: tickMs), (t) {
      elapsed += tickMs;
      final progress = (elapsed / totalMs).clamp(0.0, 1.0);
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        _cookProgress = progress;
      });
      if (progress == 1.0) {
        t.cancel();
      }
    });

    // Chờ thời gian nấu
    await Future.delayed(_currentRecipe!.cookTime);

    // Đánh giá
    final result = _evaluateSelection();
    bool success = result == 0;
    bool partial = result == 1;

    _orderTimer?.cancel();
    _cookProgressTimer?.cancel();

    if (!mounted) return;
    setState(() {
      _isCooking = false;
      _cookProgress = 1.0;
      _customerMood = success ? Mood.happy : Mood.angry;
    });

    // Logic tính điểm và thông báo
    String message;
    if (success) {
      _score += _currentRecipe!.score;
      message = 'Chuẩn món! +${_currentRecipe!.score} điểm';
    } else if (partial) {
      final pts = (_currentRecipe!.score / 2).round();
      _score += pts;
      message = 'Thiếu một vài thứ: +$pts điểm';
    } else {
      _score -= 5;
      message = 'Sai món! -5 điểm';
    }

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }

    // Chờ 1 chút rồi qua đơn mới
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    _spawnNextOrder();
  }

  // --- Build Method ---
  // Ráp các widget con lại với nhau
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            return Column(
              children: [
                // === THANH TRÊN ===
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  color: Colors.orange.shade700,
                  child: Row(
                    children: [
                      // Thẻ khách hàng
                      CustomerCard(
                        mood: _customerMood,
                        recipeName: _currentRecipe?.name ?? '-',
                        recipeIngredients:
                            _currentRecipe?.ingredients.join(" + ") ?? "-",
                        width: width * 0.35, // Chiều rộng linh hoạt
                      ),
                      const SizedBox(width: 12),
                      // Thanh điểm số & nút
                      Expanded(
                        child: GameStatsBar(
                          score: _score,
                          timeLeft: _timeLeft,
                          isMusicOn: _audioService.isMusicOn,
                          onMusicToggle: () {
                            _audioService.toggleMusic();
                            setState(() {}); // Cập nhật lại icon
                          },
                          onSkip: _spawnNextOrder,
                          onReset: () {
                            setState(() => _score = 0);
                            _spawnNextOrder();
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // === KHU VỰC CHƠI CHÍNH ===
                Expanded(
                  child: Row(
                    children: [
                      // Gian bếp (bên trái)
                      Expanded(
                        flex: 3,
                        child: KitchenPanel(
                          recipe: _currentRecipe,
                          cookProgress: _cookProgress,
                          isCooking: _isCooking,
                          onCookPressed: _onCookPressed,
                        ),
                      ),
                      // Đường ngăn cách
                      Container(width: 2, color: Colors.orange.shade100),
                      // Khung nguyên liệu (bên phải)
                      Expanded(
                        flex: 3,
                        child: IngredientPanel(
                          ingredientCatalog: ingredientCatalog,
                          pickedIngredients: _picked,
                          onTogglePick: _togglePick,
                        ),
                      ),
                    ],
                  ),
                ),

                // === THANH HƯỚNG DẪN (DƯỚI CÙNG) ===
                Container(
                  color: Colors.orange.shade100,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 16,
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.info_outline, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text('Chọn nguyên liệu rồi nhấn COOK để nấu.'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
