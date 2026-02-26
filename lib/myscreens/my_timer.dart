import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';

class My_Timer extends StatefulWidget {
  const My_Timer({Key? key}) : super(key: key);

  @override
  State<My_Timer> createState() => _My_TimerState();
}

class _My_TimerState extends State<My_Timer> with TickerProviderStateMixin {
  // Timer variables
  late Duration _duration = const Duration();
  late Timer? _timer = null;
  bool _isRunning = false;
  bool _isPaused = false;

  // Preset times in seconds
  final List<int> _presetTimes = [
    300,
    600,
    900,
    1200,
    1800
  ]; // 5min, 10min, 15min, 20min, 30min

  // Animation controllers
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  // Timer history
  List<Duration> _completedSessions = [];

  @override
  void initState() {
    super.initState();

    // Initialize animation controller
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  void _startTimer() {
    if (_duration.inSeconds == 0) {
      _showTimePickerDialog();
      return;
    }

    setState(() {
      _isRunning = true;
      _isPaused = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_duration.inSeconds > 0) {
          _duration = Duration(seconds: _duration.inSeconds - 1);
        } else {
          _timerCompleted();
        }
      });
    });

    // Start animation
    _animationController.repeat(reverse: true);
  }

  void _pauseTimer() {
    setState(() {
      _isRunning = false;
      _isPaused = true;
    });
    _timer?.cancel();
    _animationController.stop();
  }

  void _resumeTimer() {
    setState(() {
      _isRunning = true;
      _isPaused = false;
    });
    _startTimer();
  }

  void _resetTimer() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Reset Timer?"),
        content: const Text("Are you sure you want to reset the timer?"),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              "Cancel",
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _timer?.cancel();
                _duration = const Duration();
                _isRunning = false;
                _isPaused = false;
                _animationController.stop();
                _animationController.reset();
              });
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF41295A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text("Reset"),
          ),
        ],
      ),
    );
  }

  void _timerCompleted() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isPaused = false;
      _animationController.stop();
      _animationController.reset();

      // Add to history
      if (_duration.inSeconds == 0) {
        _completedSessions.insert(0, const Duration(minutes: 0));
        if (_completedSessions.length > 5) {
          _completedSessions.removeLast();
        }
      }
    });

    // Show completion dialog
    _showCompletionDialog();

    // Haptic feedback
    HapticFeedback.heavyImpact();
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text("🎉 Time's Up!"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              color: Color(0xFF4CAF50),
              size: 60,
            ),
            const SizedBox(height: 16),
            const Text(
              "Great job! You've completed your timer session.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF41295A),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 45),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text("Done"),
          ),
        ],
      ),
    );
  }

  void _showTimePickerDialog() {
    int selectedMinutes = 5;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text("Set Timer Duration"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.timer_outlined,
                  color: Color(0xFF41295A),
                  size: 40,
                ),
                const SizedBox(height: 16),
                const Text(
                  "Select minutes:",
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: DropdownButton<int>(
                    value: selectedMinutes,
                    isExpanded: true,
                    underline: const SizedBox(),
                    items:
                        [1, 2, 3, 5, 10, 15, 20, 25, 30, 45, 60].map((minutes) {
                      return DropdownMenuItem<int>(
                        value: minutes,
                        child: Text("$minutes minute${minutes > 1 ? 's' : ''}"),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedMinutes = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  "Cancel",
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _duration = Duration(minutes: selectedMinutes);
                  });
                  Navigator.pop(ctx);
                  _startTimer();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF41295A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text("Start"),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
    } else {
      return '${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                 Color(0xFF41295A),
    Color(0xFF2F0743),
              ],
            ),
            // borderRadius: BorderRadius.only(
            //   bottomLeft: Radius.circular(30),
            //   bottomRight: Radius.circular(30),
            // ),
          ),
        ),
        title: const Text(
          "Focus Timer",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: 0.5,
          ),
        ),
        leading: Container(
          margin: const EdgeInsets.only(left: 8),
          decoration: BoxDecoration(
            // color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(15),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: () => Navigator.pop(context),
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Main Timer Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF41295A),
    Color(0xFF2F0743),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF41295A).withOpacity(0.3),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Timer Display
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Circular progress
                        SizedBox(
                          width: 250,
                          height: 250,
                          child: CircularProgressIndicator(
                            value: _duration.inSeconds > 0
                                ? 1 -
                                    (_duration.inSeconds /
                                        (_duration.inSeconds +
                                            (_isRunning ? 1 : 0)))
                                : 0,
                            strokeWidth: 8,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white),
                          ),
                        ),
                        // Time text
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formatDuration(_duration),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _isRunning
                                  ? 'Focusing...'
                                  : _isPaused
                                      ? 'Paused'
                                      : 'Ready',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    // Control Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!_isRunning && !_isPaused) ...[
                          // Start button
                          _buildControlButton(
                            icon: Icons.play_arrow_rounded,
                            label: 'Start',
                            color: Colors.white,
                            textColor: const Color(0xFF41295A),
                            onPressed: _startTimer,
                          ),
                        ] else if (_isRunning) ...[
                          // Pause button
                          _buildControlButton(
                            icon: Icons.pause_rounded,
                            label: 'Pause',
                            color: Colors.white,
                            textColor: const Color(0xFFFFA726),
                            onPressed: _pauseTimer,
                          ),
                          const SizedBox(width: 16),
                          // Reset button
                          _buildControlButton(
                            icon: Icons.restart_alt_rounded,
                            label: 'Reset',
                            color: Colors.white.withOpacity(0.2),
                            textColor: Colors.white,
                            onPressed: _resetTimer,
                          ),
                        ] else if (_isPaused) ...[
                          // Resume button
                          _buildControlButton(
                            icon: Icons.play_arrow_rounded,
                            label: 'Resume',
                            color: Colors.white,
                            textColor: const Color(0xFF4CAF50),
                            onPressed: _resumeTimer,
                          ),
                          const SizedBox(width: 16),
                          // Reset button
                          _buildControlButton(
                            icon: Icons.restart_alt_rounded,
                            label: 'Reset',
                            color: Colors.white.withOpacity(0.2),
                            textColor: Colors.white,
                            onPressed: _resetTimer,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Preset Times Section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      "Quick Presets",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 50,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _presetTimes.length,
                      itemBuilder: (context, index) {
                        final minutes = _presetTimes[index] ~/ 60;
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _timer?.cancel();
                                _duration =
                                    Duration(seconds: _presetTimes[index]);
                                _isRunning = false;
                                _isPaused = false;
                                _animationController.stop();
                                _animationController.reset();
                              });
                            },
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(
                                  color:
                                      _duration.inSeconds == _presetTimes[index]
                                          ? const Color(0xFF41295A)
                                          : Colors.grey.shade200,
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _duration.inSeconds ==
                                            _presetTimes[index]
                                        ? const Color(0xFF41295A)
                                            .withOpacity(0.2)
                                        : Colors.grey.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  "$minutes min",
                                  style: TextStyle(
                                    color: _duration.inSeconds ==
                                            _presetTimes[index]
                                        ? const Color(0xFF41295A)
                                        : const Color(0xFF2D3142),
                                    fontWeight: _duration.inSeconds ==
                                            _presetTimes[index]
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Custom Timer Button
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF41295A).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.timer_outlined,
                        color: Color(0xFF41295A),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Custom Timer",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D3142),
                            ),
                          ),
                          Text(
                            "Set your own duration",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _showTimePickerDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF41295A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                      ),
                      child: const Text("Set"),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Timer History
              if (_completedSessions.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.history_rounded,
                              color: Color(0xFF41295A), size: 20),
                          SizedBox(width: 8),
                          Text(
                            "Recent Sessions",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D3142),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ..._completedSessions.take(3).map((session) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF4CAF50),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                "Completed ${_formatDuration(session)} session",
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF2D3142),
                                ),
                              ),
                              const Spacer(),
                              const Icon(
                                Icons.check_circle,
                                color: Color(0xFF4CAF50),
                                size: 16,
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required Color textColor,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: textColor, size: 28),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
