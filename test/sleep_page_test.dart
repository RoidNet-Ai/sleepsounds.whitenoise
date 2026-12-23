import 'dart:io';
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sounds/features/sleep/sleep_page.dart';
void main(){
 setUpAll(() async {
  for (final f in [('Roboto','InterVariable.ttf'),('Almarai','Almarai-Regular.ttf'),('MaterialIcons','MaterialIcons-Regular.otf')]) {
   final b = await File('test/fonts/${f.$2}').readAsBytes();
   await (FontLoader(f.$1)..addFont(Future.value(ByteData.sublistView(b)))).load();
  }
 });
 for (final lang in ['en','ar']) {
  testWidgets('sleep page $lang', (tester) async {
  tester.view.physicalSize=const Size(1080,2340);tester.view.devicePixelRatio=3; addTearDown(tester.view.reset);
  final key=GlobalKey();
  await tester.pumpWidget(MaterialApp(locale:Locale(lang),supportedLocales:const[Locale('en'),Locale('ar')],localizationsDelegates:GlobalMaterialLocalizations.delegates,theme:ThemeData(useMaterial3:true,colorSchemeSeed:Colors.indigo,fontFamily:lang=='ar'?'Almarai':'Roboto'),home:RepaintBoundary(key:key,child:const SleepPage())));
  await tester.pumpAndSettle();
  expect(find.text('23:15'),findsOneWidget);
  if (Platform.environment['SCREENSHOTS'] == '1') {
   await tester.runAsync(() async {
   final img=await (key.currentContext!.findRenderObject() as RenderRepaintBoundary).toImage(pixelRatio:3);
   final b=await img.toByteData(format:ui.ImageByteFormat.png);await File('test/captures/sleep_$lang.png').writeAsBytes(b!.buffer.asUint8List());
   });
  }
  expect(tester.takeException(),isNull);
 });
 }
}
