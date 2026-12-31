import 'package:flutter_test/flutter_test.dart';
import 'package:open_source_app_platform/main.dart';
void main(){testWidgets('shows dashboard title',(tester)async{await tester.pumpWidget(const PlatformApp());expect(find.text('Project Dashboard'),findsOneWidget);});}
