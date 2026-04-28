import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solid_flutter/solid_flutter.dart';

class _App extends StatelessWidget {
  const _App({
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      builder: (context, _) {
        return Shimmer(
          linearGradient: LinearGradient(
            colors: [
              Colors.grey.shade300,
              Colors.grey.shade100,
              Colors.grey.shade300,
            ],
            stops: const [
              0.1,
              0.3,
              0.4,
            ],
            begin: const Alignment(-1.0, -0.3),
            end: const Alignment(1.0, 0.3),
            tileMode: TileMode.clamp,
          ),
          child: child,
        );
      },
    );
  }
}

void main() {
  group('Shimmer does not schedule new frames when', () {
    testWidgets('ShimmerLoading descendants are set to isLoading: false', (tester) async {
      await tester.pumpWidget(
        _App(
          child: ShimmerLoading(
            isLoading: false,
            child: LoadingPlaceholder(
              height: 100,
              width: 100,
            ),
          ),
        ),
      );

      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    });

    testWidgets('There are no ShimmerLoading descendants', (tester) async {
      await tester.pumpWidget(
        const _App(
          child: LoadingPlaceholder(
            height: 100,
            width: 100,
          ),
        ),
      );

      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    });
  });

  testWidgets('Shimmer schedules new frames when a ShimmerLoading descentant has isLoading: true', (tester) async {
    await tester.pumpWidget(
      _App(
        child: ShimmerLoading(
          isLoading: true,
          child: LoadingPlaceholder(
            height: 100,
            width: 100,
          ),
        ),
      ),
    );

    expect(SchedulerBinding.instance.hasScheduledFrame, isTrue);
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('Shimmer animation starts and stops when ShimmerLoading isLoading changes', (tester) async {
    await tester.pumpWidget(
      _App(
        child: ShimmerLoading(
          isLoading: false,
          child: LoadingPlaceholder(
            height: 100,
            width: 100,
          ),
        ),
      ),
    );

    expect(tester.hasRunningAnimations, isFalse);

    await tester.pumpWidget(
      _App(
        child: ShimmerLoading(
          isLoading: true,
          child: LoadingPlaceholder(
            height: 100,
            width: 100,
          ),
        ),
      ),
    );

    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpWidget(
      _App(
        child: ShimmerLoading(
          isLoading: false,
          child: LoadingPlaceholder(
            height: 100,
            width: 100,
          ),
        ),
      ),
    );

    expect(tester.hasRunningAnimations, isFalse);
  });
}
