import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/widgets/app_text_scale.dart';

void main() {
  Future<double> scaleUnder(
    WidgetTester tester,
    AppTextSize size, {
    double system = 1,
  }) async {
    late double seen;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(system)),
        child: AppTextScale(
          size: size,
          child: Builder(
            builder: (context) {
              seen = MediaQuery.textScalerOf(context).scale(10) / 10;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    return seen;
  }

  testWidgets('standard leaves the system scale alone', (tester) async {
    expect(await scaleUnder(tester, AppTextSize.standard, system: 1.2), 1.2);
  });

  testWidgets('a larger size multiplies the system scale', (tester) async {
    expect(await scaleUnder(tester, AppTextSize.large), closeTo(1.15, 1e-9));
    expect(
      await scaleUnder(tester, AppTextSize.larger, system: 1.2),
      closeTo(1.56, 1e-9),
    );
  });
}
