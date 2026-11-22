import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:memory_drop/presentation/widgets/gift_share_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android share sheet receives a text invitation', (tester) async {
    await const GiftShareService().share('Memory Drop test invitation');
  });
}
