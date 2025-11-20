import 'base_fraction_controller.dart';
import '../domain/fraction_problem.dart';

enum FractionMulDivMode { mul, div, both }

class FractionMulDivController extends BaseFractionController {
  FractionMulDivMode operationMode = FractionMulDivMode.mul;

  void updateMode(FractionMulDivMode m) {
    operationMode = m;
    regenerate(); // antes: _generate()
  }

  @override
  List<FractionOp> allowedOps() {
    switch (operationMode) {
      case FractionMulDivMode.mul:
        return [FractionOp.mul];
      case FractionMulDivMode.div:
        return [FractionOp.div];
      case FractionMulDivMode.both:
        return [FractionOp.mul, FractionOp.div];
    }
  }
}
