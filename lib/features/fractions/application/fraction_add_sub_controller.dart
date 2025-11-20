import 'base_fraction_controller.dart';
import '../domain/fraction_problem.dart';

class FractionAddSubController extends BaseFractionController {
  @override
  List<FractionOp> allowedOps() => [FractionOp.add, FractionOp.sub];
}
