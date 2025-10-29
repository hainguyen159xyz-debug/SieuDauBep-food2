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
import 'package:video_player/video_player.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  // --- Services ---
  final AudioService _audioService = AudioService();
  final ScoreService _scoreService = ScoreService();
  late VideoPlayerController _videoController;

  // --- Game State ---
  final Random _rand = Random();
  Recipe? _currentRecipe;
  final List<String> _picked = [];
  int _score = 0;
  Mood _customerMood = Mood.normal;
  Timer? _orderTimer;
  int _timeLeft = 0;
  bool _isGameOver = false;
  bool _levelComplete = false;
  int _mistakeCount = 0;

  bool _isCooking = false;
  double _cookProgress = 0.0;
  Timer? _cookProgressTimer;

  // --- CẤP ĐỘ & ĐƠN HÀNG ---
  int _level = 1;
  int _servedCount = 0;
  final List<int> _levelGoals = [3, 7, 12, 18, 25];
  List<Recipe> _orderRecipes = [];
  final int _reduceSecondsPerLevel = 2;
  final int _minSecondsPerDish = 5;

  // --- Lifecycle ---
  @override
  void initState() {
    super.initState();

    // Video nền
    _videoController = VideoPlayerController.asset('assets/12345.mp4')
      ..initialize().then((_) {
        _videoController.setLooping(true);
        _videoController.setVolume(0);
        _videoController.play();
        if (mounted) setState(() {});
      });

    // Start music + first order
    _audioService.playBackgroundMusic();

    // Start first order
    _spawnNextOrder();
  }

  @override
  void dispose() {
    _cancelAllTimers();
    try {
      _videoController.dispose();
    } catch (_) {}
    _audioService.dispose();
    _scoreService.saveScore(_score);
    super.dispose();
  }

  // --- Helper dọn timers / trạng thái ---
  void _cancelAllTimers() {
    _orderTimer?.cancel();
    _orderTimer = null;
    _cookProgressTimer?.cancel();
    _cookProgressTimer = null;
  }

  /// Dừng toàn bộ game khi thua: dừng timers, audio, video (nếu cần).
  void _endGameButKeepScreenShown() {
    _cancelAllTimers();
    _audioService.stopBackgroundMusic();
    try {
      _videoController.pause();
    } catch (_) {}
    setState(() {
      _isGameOver = true;
    });
  }

  /// Reset toàn bộ game để chơi lại (khởi tạo lại trạng thái)
  void _resetGameFull({bool keepScore = false}) {
    _cancelAllTimers();
    // reset trạng thái chính
    _picked.clear();
    _orderRecipes.clear();
    _currentRecipe = null;
    _isCooking = false;
    _cookProgress = 0.0;
    if (!keepScore) _score = 0;
    _level = 1;
    _servedCount = 0;
    _isGameOver = false;
    _levelComplete = false;
    // resume media
    _audioService.playBackgroundMusic();
    try {
      if (!_videoController.value.isPlaying) _videoController.play();
    } catch (_) {}
    // spawn first order after reset
    _spawnNextOrder(resetTimer: true);
  }

  // --- Logic chính ---
  void _spawnNextOrder({bool resetTimer = false}) {
    // always cancel previous order timer to avoid duplicates
    if (resetTimer) {
      _orderTimer?.cancel();
      _orderTimer = null;
    } else {
      // defensive: if existing timer exists cancel it anyway to avoid duplicates
      _orderTimer?.cancel();
      _orderTimer = null;
    }

    // cancel cook timer when new order is created
    _cookProgressTimer?.cancel();
    _cookProgressTimer = null;

    // if game over, don't spawn
    if (_isGameOver) return;

    // ✅ Quy định rõ ràng: cấp 1 -> 1 món, cấp 2 -> 2 món, cấp 3+ -> 3 món
    int dishCount = 1;
    if (_level == 2) dishCount = 2;
    else if (_level >= 3) dishCount = 3;

    // ✅ Lấy đúng số món từ danh sách công thức
    final List<Recipe> pool = List<Recipe>.from(recipesPool)..shuffle(_rand);
    final List<Recipe> selected = pool.take(dishCount).toList();

    setState(() {
      _isCooking = false;
      _cookProgress = 0.0;
      _picked.clear();
      _customerMood = Mood.normal;
      _orderRecipes = selected;
      _currentRecipe = null;
      _levelComplete = false;

      // ✅ Thời gian chọn nguyên liệu và nấu
      int total = 0;
      for (final r in _orderRecipes) {
        final int base = r.cookTime.inSeconds;
        final int reduced = base - (_level - 1) * _reduceSecondsPerLevel;
        total += max(reduced, _minSecondsPerDish);
      }
      _timeLeft = total + 8;
    });

    // Ensure no previous timer left
    _orderTimer?.cancel();

    // ✅ Đếm ngược thời gian
    _orderTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_isGameOver) {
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
    // if was cooking, ignore (logic: timeout shouldn't fire when cooking)
    if (_isCooking) return;

    // remove pending timers & penalize
    _orderTimer?.cancel();
    _orderTimer = null;

    setState(() {
      _customerMood = Mood.angry;
      _score -= 10;
    });

    // clear existing snackbars to avoid stacking
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Khách bỏ đi vì quá lâu! -10 điểm')),
    );

    // if score <= 0 => game over: stop everything and show dialog
    if (_score <= 0) {
      _endGameButKeepScreenShown();
      // ensure score is not negative
      setState(() {
        _score = 0;
      });

      // show modal dialog (block UI); buttons: Play again or Exit
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text('💀 Bạn đã thua!'),
          content: const Text('Điểm của bạn đã quá thấp. Hãy thử lại nhé!'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // đóng dialog
                // reset toàn bộ game
                _resetGameFull(keepScore: false);
              },
              child: const Text('Chơi lại'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Thoát'),
            ),
          ],
        ),
      );
      return;
    }

    // otherwise spawn next order after short delay
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted || _isGameOver) return;
      _spawnNextOrder(resetTimer: true);
    });
  }

  void _togglePick(String ing) {
    if (_isCooking || _isGameOver) return;
    setState(() {
      if (_picked.contains(ing)) {
        _picked.remove(ing);
      } else {
        _picked.add(ing);
      }
    });
  }

  Future<void> _onCookPressed() async {
    if (_orderRecipes.isEmpty || _isCooking || _isGameOver) return;

    setState(() {
      _isCooking = true;
      _cookProgress = 0.0;
    });

    // Gộp tất cả nguyên liệu của các món khách gọi
    final Set<String> requiredAll = {};
    for (final r in _orderRecipes) {
      requiredAll.addAll(r.ingredients);
    }

    final pickedSet = Set<String>.from(_picked);
    final bool allMatch = requiredAll.every((ing) => pickedSet.contains(ing));

    // Tính thời gian nấu tổng
    int totalCookSec = _orderRecipes.fold(0, (sum, r) {
      final reduced = max(
        _minSecondsPerDish,
        r.cookTime.inSeconds - (_level - 1) * _reduceSecondsPerLevel,
      );
      return sum + reduced;
    });

    final int waitMs = max(0, totalCookSec * 1000);
    const tickMs = 80;
    int elapsed = 0;

    // ensure previous cook timer canceled
    _cookProgressTimer?.cancel();
    _cookProgressTimer = Timer.periodic(const Duration(milliseconds: tickMs),
        (t) {
      elapsed += tickMs;
      final progress = waitMs == 0 ? 1.0 : elapsed / max(1, waitMs);
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _cookProgress = progress.clamp(0.0, 1.0));
      if (elapsed >= waitMs) {
        t.cancel();
      }
    });

    // wait for cooking to finish
    await Future.delayed(Duration(milliseconds: waitMs));

    // when done: cancel timers to be safe
    _orderTimer?.cancel();
    _orderTimer = null;
    _cookProgressTimer?.cancel();
    _cookProgressTimer = null;

    if (!mounted) return;

    setState(() {
      _isCooking = false;
      _cookProgress = 1.0;
    });

    if (allMatch) {
      int totalScore = _orderRecipes.fold(0, (sum, r) => sum + r.score);
      setState(() {
        _score += totalScore;
        _servedCount++;
        _customerMood = Mood.happy;
      });

      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Chuẩn món! +$totalScore điểm 🎉')),
      );

      _checkLevelUp();
    } else {
      setState(() {
        _score -= 12;
        _customerMood = Mood.angry;
      });

      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sai nguyên liệu! -12 điểm 😡')),
      );

      // if score dropped below or equal zero after wrong cook
      if (_score <= 0) {
        _endGameButKeepScreenShown();
        setState(() => _score = 0);
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            title: const Text('💀 Bạn đã thua!'),
            content: const Text('Điểm của bạn đã quá thấp. Hãy thử lại nhé!'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _resetGameFull();
                },
                child: const Text('Chơi lại'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text('Thoát'),
              ),
            ],
          ),
        );
        return;
      }
    }

    _picked.clear();

    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    _spawnNextOrder(resetTimer: true);
  }

  void _checkLevelUp() {
    if (_level > _levelGoals.length) return;

    int goal = _levelGoals[_level - 1];

    // Nếu đã phục vụ đủ khách để lên cấp
    if (_servedCount >= goal) {
      setState(() {
        _level++;
        _servedCount = 0;
        _levelComplete = true;
      });

      // pause timers to avoid overlap during dialog
      _cancelAllTimers();

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: Text('🎉 Lên cấp ${_level}!'),
          content: Text('Bạn đã phục vụ đủ $goal khách, chúc mừng lên cấp mới!'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _levelComplete = false; // reset cờ
                });
                _spawnNextOrder(resetTimer: true);
              },
              child: const Text('Tiếp tục'),
            ),
          ],
        ),
      );
    } else {
      // cập nhật lại thanh exp khi phục vụ 1 khách
      setState(() {});
    }
  }

  // --- UI ---
  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 🎬 Video nền
        if (_videoController.value.isInitialized)
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _videoController.value.size.width,
              height: _videoController.value.size.height,
              child: VideoPlayer(_videoController),
            ),
          ),

        // 🧡 Lớp giao diện game
        Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                return Column(
                  children: [
                    // === THANH TRÊN ===
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      color: Colors.transparent,
                      child: Row(
                        children: [
                          CustomerCard(
                            mood: _customerMood,
                            recipeName: _orderRecipes.isNotEmpty
                                ? _orderRecipes.map((r) => r.name).join(" + ")
                                : "-",
                            recipeIngredients: _orderRecipes.isNotEmpty
                                ? _orderRecipes.map((r) => r.ingredients.join(" + ")).join(" | ")
                                : "-",
                            width: width * 0.35,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GameStatsBar(
                              score: _score,
                              level: _level,
                              timeLeft: _timeLeft,
                              isMusicOn: _audioService.isMusicOn,
                              onMusicToggle: () {
                                _audioService.toggleMusic();
                                setState(() {});
                              },
                              onSkip: () {
                                // skip: spawn next order and ensure timers handled
                                _spawnNextOrder(resetTimer: true);
                              },
                              onReset: () {
                                // Reset button: reset score and spawn next order (like trước)
                                _cancelAllTimers();
                                setState(() {
                                  _score = 0;
                                });
                                _resetGameFull();
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    // === THANH TIẾN TRÌNH ===
                    // === THANH TIẾN TRÌNH (NHỎ GỌN DƯỚI NÚT) ===
Padding(
  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
  child: ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: LinearProgressIndicator(
      value: (_level <= _levelGoals.length)
          ? (_servedCount / _levelGoals[_level - 1]).clamp(0.0, 1.0)
          : 1.0,
      backgroundColor: Colors.white.withValues(alpha: 0.2),
      color: Colors.lightGreenAccent.shade400,
      minHeight: 6, // mảnh hơn
    ),
  ),
),
Center(
  child: Text(
    'Cấp $_level: $_servedCount / ${_levelGoals[_level - 1]} khách',
    style: const TextStyle(
      fontSize: 12,
      color: Colors.white,
      fontStyle: FontStyle.italic,
    ),
  ),
),
const SizedBox(height: 4),


                    // === KHU VỰC BẾP ===
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: KitchenPanel(
                              recipe: _orderRecipes.isNotEmpty ? _orderRecipes.first : null,
                              orderRecipes: _orderRecipes,
                              cookProgress: _cookProgress,
                              isCooking: _isCooking,
                              onCookPressed: _onCookPressed,
                            ),
                          ),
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

                    // === THANH THÔNG TIN ===
                    Container(
                      color: Colors.orange.shade100.withOpacity(0.9),
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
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
        ),
      ],
    );
  }
}
