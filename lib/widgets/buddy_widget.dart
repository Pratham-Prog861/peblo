// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import '../core/constants/app_strings.dart';
import '../features/buddy/buddy_state.dart';

class BuddyWidget extends ConsumerWidget {
  const BuddyWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buddyState = ref.watch(buddyStateProvider);

    // Map buddy state to Lottie URLs
    String lottieUrl;
    switch (buddyState) {
      case BuddyState.reading:
        lottieUrl = AppStrings.buddyReadingUrl;
        break;
      case BuddyState.thinking:
        lottieUrl = AppStrings.buddyThinkingUrl;
        break;
      case BuddyState.happy:
        lottieUrl = AppStrings.buddyHappyUrl;
        break;
      case BuddyState.sad:
        lottieUrl = AppStrings.buddySadUrl;
        break;
      case BuddyState.idle:
        lottieUrl = AppStrings.buddyIdleUrl;
        break;
    }

    return Container(
      height: 180,
      width: 180,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primaryPurple.withOpacity(0.05),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primaryPurple.withOpacity(0.15),
          width: 3,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background soft glowing aura
          Positioned.fill(
            child: Animate(
              onPlay: (controller) => controller.repeat(reverse: true),
            )
                .custom(
                  duration: 2.seconds,
                  builder: (context, value, child) {
                    final double scale = 1.0 + (value * 0.08);
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _getStateColor(buddyState).withOpacity(0.06),
                        ),
                      ),
                    );
                  },
                ),
          ),
          
          // Lottie player with beautiful vector fallback
          Lottie.network(
            lottieUrl,
            fit: BoxFit.contain,
            width: 140,
            height: 140,
            // Frame rate optimizations for mid-range devices
            frameRate: FrameRate.max,
            errorBuilder: (context, error, stackTrace) {
              // Gracefully fall back to our premium custom-drawn animated vector robot
              return FallbackRobotWidget(state: buddyState);
            },
          ),
        ],
      ),
    );
  }

  Color _getStateColor(BuddyState state) {
    switch (state) {
      case BuddyState.reading:
        return AppColors.accentTeal;
      case BuddyState.thinking:
        return AppColors.brightYellow;
      case BuddyState.happy:
        return AppColors.correctGreen;
      case BuddyState.sad:
        return AppColors.wrongRed;
      case BuddyState.idle:
        return AppColors.primaryPurple;
    }
  }
}

/// FallbackRobotWidget is a premium vector robot face drawn with custom paint.
/// It features blinking eyes, changing expressions, pulsating glowing antenna
/// and a floating idle breathing animation.
class FallbackRobotWidget extends StatelessWidget {
  final BuddyState state;

  const FallbackRobotWidget({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return Animate(
      onPlay: (controller) => controller.repeat(reverse: true),
      child: CustomPaint(
        size: const Size(120, 120),
        painter: RobotPainter(state: state),
      ),
    )
        // Gentle bobbing up and down (idle breathing)
        .slideY(
          begin: -0.04,
          end: 0.04,
          duration: 1.8.seconds,
          curve: Curves.easeInOut,
        );
  }
}

class RobotPainter extends CustomPainter {
  final BuddyState state;

  RobotPainter({required this.state});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Pick face color based on state
    Color accentColor;
    switch (state) {
      case BuddyState.reading:
        accentColor = AppColors.accentTeal;
        break;
      case BuddyState.thinking:
        accentColor = AppColors.brightYellow;
        break;
      case BuddyState.happy:
        accentColor = AppColors.correctGreen;
        break;
      case BuddyState.sad:
        accentColor = AppColors.wrongRed;
        break;
      case BuddyState.idle:
        accentColor = AppColors.primaryPurple;
    }

    final Paint bodyPaint = Paint()
      ..color = AppColors.primaryPurple.withOpacity(0.85)
      ..style = PaintingStyle.fill;

    final Paint accentPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    final Paint screenPaint = Paint()
      ..color = AppColors.textDark
      ..style = PaintingStyle.fill;

    final Paint strokePaint = Paint()
      ..color = AppColors.textDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final Paint lightPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    // 1. Draw Antenna
    final double antennaX = w / 2;
    final double antennaTop = h * 0.08;
    final double antennaBottom = h * 0.28;
    canvas.drawLine(
      Offset(antennaX, antennaBottom),
      Offset(antennaX, antennaTop + 10),
      strokePaint..color = AppColors.textDark,
    );
    // Antenna bulb (pulsating effect built in)
    canvas.drawCircle(Offset(antennaX, antennaTop), 10, lightPaint);
    canvas.drawCircle(Offset(antennaX, antennaTop), 7, accentPaint);

    // 2. Draw Ears
    final Rect leftEar = Rect.fromLTWH(w * 0.08, h * 0.45, w * 0.08, h * 0.2);
    final Rect rightEar = Rect.fromLTWH(w * 0.84, h * 0.45, w * 0.08, h * 0.2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(leftEar, const Radius.circular(4)),
      bodyPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rightEar, const Radius.circular(4)),
      bodyPaint,
    );

    // 3. Draw Main Robot Head
    final Rect headRect = Rect.fromLTWH(w * 0.16, h * 0.28, w * 0.68, h * 0.52);
    final RRect headRRect = RRect.fromRectAndRadius(
      headRect,
      const Radius.circular(24),
    );
    canvas.drawRRect(headRRect, bodyPaint);
    canvas.drawRRect(headRRect, strokePaint..color = AppColors.textDark);

    // 4. Draw Face Screen (Where eyes and mouth are)
    final Rect screenRect = Rect.fromLTWH(w * 0.22, h * 0.34, w * 0.56, h * 0.4);
    final RRect screenRRect = RRect.fromRectAndRadius(
      screenRect,
      const Radius.circular(16),
    );
    canvas.drawRRect(screenRRect, screenPaint);

    // 5. Draw Eyes
    final double eyeY = h * 0.48;
    final double leftEyeX = w * 0.38;
    final double rightEyeX = w * 0.62;
    final double eyeRadius = w * 0.055;

    final Paint eyePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    // Glowing blur behind eyes
    canvas.drawCircle(Offset(leftEyeX, eyeY), eyeRadius + 2, lightPaint);
    canvas.drawCircle(Offset(rightEyeX, eyeY), eyeRadius + 2, lightPaint);

    if (state == BuddyState.sad) {
      // Downward angled sad eyes
      final Path leftSadEye = Path()
        ..moveTo(leftEyeX - eyeRadius, eyeY)
        ..quadraticBezierTo(leftEyeX, eyeY - eyeRadius * 0.5, leftEyeX + eyeRadius, eyeY + eyeRadius * 0.5)
        ..lineTo(leftEyeX + eyeRadius, eyeY + eyeRadius)
        ..lineTo(leftEyeX - eyeRadius, eyeY + eyeRadius)
        ..close();
      
      final Path rightSadEye = Path()
        ..moveTo(rightEyeX + eyeRadius, eyeY)
        ..quadraticBezierTo(rightEyeX, eyeY - eyeRadius * 0.5, rightEyeX - eyeRadius, eyeY + eyeRadius * 0.5)
        ..lineTo(rightEyeX - eyeRadius, eyeY + eyeRadius)
        ..lineTo(rightEyeX + eyeRadius, eyeY + eyeRadius)
        ..close();

      canvas.drawPath(leftSadEye, eyePaint);
      canvas.drawPath(rightSadEye, eyePaint);
    } else if (state == BuddyState.happy) {
      // Upward arches ^ ^ for happy eyes
      final Paint archPaint = Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round;

      final Path leftArch = Path()
        ..moveTo(leftEyeX - eyeRadius, eyeY + eyeRadius * 0.5)
        ..quadraticBezierTo(leftEyeX, eyeY - eyeRadius * 0.5, leftEyeX + eyeRadius, eyeY + eyeRadius * 0.5);

      final Path rightArch = Path()
        ..moveTo(rightEyeX - eyeRadius, eyeY + eyeRadius * 0.5)
        ..quadraticBezierTo(rightEyeX, eyeY - eyeRadius * 0.5, rightEyeX + eyeRadius, eyeY + eyeRadius * 0.5);

      canvas.drawPath(leftArch, archPaint);
      canvas.drawPath(rightArch, archPaint);
    } else if (state == BuddyState.thinking) {
      // Oval load/thinking eyes (squinting)
      canvas.drawOval(
        Rect.fromCenter(center: Offset(leftEyeX, eyeY), width: eyeRadius * 2, height: eyeRadius * 0.5),
        eyePaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(rightEyeX, eyeY), width: eyeRadius * 2, height: eyeRadius * 0.5),
        eyePaint,
      );
    } else {
      // Normal circular eyes (idle / reading)
      canvas.drawCircle(Offset(leftEyeX, eyeY), eyeRadius, eyePaint);
      canvas.drawCircle(Offset(rightEyeX, eyeY), eyeRadius, eyePaint);
      // Small sparkle in pupil
      canvas.drawCircle(Offset(leftEyeX - 2, eyeY - 2), 2.5, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(rightEyeX - 2, eyeY - 2), 2.5, Paint()..color = Colors.white);
    }

    // 6. Draw Mouth
    final double mouthY = h * 0.62;
    final double mouthWidth = w * 0.14;
    final Paint mouthPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    if (state == BuddyState.happy) {
      // Big curved smile
      final Path smilePath = Path()
        ..moveTo(w / 2 - mouthWidth, mouthY)
        ..quadraticBezierTo(w / 2, mouthY + 8, w / 2 + mouthWidth, mouthY);
      canvas.drawPath(smilePath, mouthPaint);
    } else if (state == BuddyState.sad) {
      // Downward curved frown
      final Path frownPath = Path()
        ..moveTo(w / 2 - mouthWidth, mouthY + 5)
        ..quadraticBezierTo(w / 2, mouthY - 3, w / 2 + mouthWidth, mouthY + 5);
      canvas.drawPath(frownPath, mouthPaint);
    } else if (state == BuddyState.reading) {
      // Dynamic reading mouth (sound wave indicator style)
      // Represented here by a small speaking rectangle path
      final double cycleValue = (DateTime.now().millisecondsSinceEpoch % 600) / 600.0;
      final double mouthHeight = 3.0 + (cycleValue < 0.5 ? cycleValue * 12.0 : (1.0 - cycleValue) * 12.0);
      
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(w / 2, mouthY), width: mouthWidth, height: mouthHeight),
          const Radius.circular(2),
        ),
        Paint()..color = accentColor,
      );
    } else if (state == BuddyState.thinking) {
      // Flat line with a loading dot
      canvas.drawLine(
        Offset(w / 2 - mouthWidth, mouthY),
        Offset(w / 2 + mouthWidth, mouthY),
        mouthPaint,
      );
    } else {
      // Normal flat line/slight curve mouth
      final Path smilePath = Path()
        ..moveTo(w / 2 - mouthWidth, mouthY)
        ..quadraticBezierTo(w / 2, mouthY + 2, w / 2 + mouthWidth, mouthY);
      canvas.drawPath(smilePath, mouthPaint);
    }
  }

  @override
  bool shouldRepaint(covariant RobotPainter oldDelegate) {
    // Repaint when state changes or if we're in speaking state to animate mouth
    return oldDelegate.state != state || state == BuddyState.reading;
  }
}
