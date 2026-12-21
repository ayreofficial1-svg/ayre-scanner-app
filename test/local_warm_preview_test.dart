import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ayre_scanner/main.dart' show AppThemeController;
import 'package:ayre_scanner/services/auth_service.dart';
import 'package:ayre_scanner/services/market_data_service.dart';
import 'package:ayre_scanner/services/market_models.dart';
import 'package:ayre_scanner/services/settings_store.dart';
import 'package:ayre_scanner/services/paywall_test_switch.dart';
import 'package:ayre_scanner/services/subscription_service.dart';
import 'package:ayre_scanner/services/subscription_gateway.dart';
import 'package:ayre_scanner/services/subscription_models.dart';
import 'package:ayre_scanner/services/stock_logo_service.dart';
import 'package:ayre_scanner/screens/home_tab.dart';
import 'package:ayre_scanner/screens/profile_tab.dart';
import 'package:ayre_scanner/screens/weekly_reports_tab.dart';
import 'package:ayre_scanner/screens/learn_tab.dart';
import 'package:ayre_scanner/screens/settings_screen.dart';
import 'package:ayre_scanner/screens/login_screen.dart';
import 'package:ayre_scanner/screens/register_screen.dart';
import 'package:ayre_scanner/screens/lesson_screen.dart';
import 'package:ayre_scanner/screens/learning_library.dart';
import 'package:ayre_scanner/screens/paywall_screen.dart';
import 'package:ayre_scanner/screens/practice_screen.dart';
import 'package:ayre_scanner/screens/daily_concept_screen.dart';
import 'package:ayre_scanner/screens/delete_account_screen.dart';
import 'package:ayre_scanner/screens/subscription_status_screen.dart';
import 'package:ayre_scanner/widgets/ayre_bottom_nav.dart';
import 'package:ayre_scanner/widgets/ayre_components.dart';
import 'package:ayre_scanner/widgets/auth_widgets.dart';
import 'package:ayre_scanner/widgets/ayre_instrument_tile.dart';
import 'package:ayre_scanner/widgets/ayre_charts.dart';
import 'package:ayre_scanner/widgets/locked_recommendations.dart';
import 'package:ayre_scanner/widgets/recommendation_levels.dart';
import 'package:ayre_scanner/learning/learning_repository.dart';
import 'package:ayre_scanner/learning/lesson_progress.dart';
import 'package:ayre_scanner/learning/learning_glossary.dart';
import 'package:ayre_scanner/onboarding/onboarding_flow.dart';
import 'package:ayre_scanner/onboarding/onboarding_examples.dart';
import 'package:ayre_scanner/onboarding/onboarding_sample_data.dart';
import 'package:ayre_scanner/theme/app_theme.dart';
class SampleAccount extends Fake implements AuthService {
  final user=ValueNotifier<AuthUser?>(const AuthUser(uid:'preview',email:'reader@example.com',displayName:'Aarav Shah',emailVerified:true));
  final phase=ValueNotifier(AuthPhase.signedIn);
  final notice=ValueNotifier<String?>(null);
  AuthUser? get currentUser=>user.value;
}
class Samples extends Fake implements MarketDataService {
  Future<DataResult<ComplianceInfo>> getComplianceInfo() async=>const DataResult.empty();
  Future<DataResult<List<Course>>> getCourses() async=>const DataResult.empty();
  Future<DataResult<List<InsightNote>>> getInsightNotes() async=>const DataResult.empty();
  Future<DataResult<List<WeeklyReport>>> getWeeklyReports() async=>DataResult.ready([OnboardingSamples.report]);
  Future<DataResult<List<Signal>>> getSignals() async=>const DataResult.ready([
    Signal(symbol:'LGEINDIA',name:'LG Electronics India',entry:100,entryRange:(low:98,high:102),exitPrice:120,exitRange:(low:118,high:122),stop:90,addedOn:'2026-06-09',rationale:'Repeat orders grew. The recommendation depends on customers returning.'),
  ]);
}
class SampleStore extends NoStoreSubscriptionGateway {
  Future<bool> isAvailable() async=>true;
  Future<PlanLoadResult> loadPlans(Set<String> ids) async=>const PlanLoadResult.plans([
    SubscriptionPlan(productId:'example',title:'Monthly',price:'₹499',period:'month',billingMonths:1),
    SubscriptionPlan(productId:'example2',title:'Annual',price:'₹4,999',period:'year',billingMonths:12),
  ]);
}
const output='build/warm-preview';
const gray=ColorFilter.matrix([.2126,.7152,.0722,0,0,.2126,.7152,.0722,0,0,.2126,.7152,.0722,0,0,0,0,0,1,0]);
Future<ui.Image> read(String path)async{
  final codec=await ui.instantiateImageCodec(await File(path).readAsBytes());
  final img=(await codec.getNextFrame()).image;codec.dispose();return img;
}
Future<void> write(ui.PictureRecorder rec,String file,int w,int h)async{
  final pic=rec.endRecording();final img=await pic.toImage(w,h);
  final bytes=await img.toByteData(format:ui.ImageByteFormat.png);
  await File('$output/$file.png').writeAsBytes(bytes!.buffer.asUint8List());pic.dispose();img.dispose();
}
Future<void> save(String name,List<ui.Image> images,{bool mono=false,double scale=1,int columns=1})async{
  final w=(images.first.width*scale).round(),h=(images.first.height*scale).round();
  final recorder=ui.PictureRecorder();final canvas=Canvas(recorder);
  final paint=Paint()..filterQuality=FilterQuality.medium;
  if(mono)paint.colorFilter=gray;
  for(final (i,img) in images.indexed){
    canvas.drawImageRect(img,Rect.fromLTWH(0,0,img.width.toDouble(),img.height.toDouble()),Rect.fromLTWH((i%columns)*w.toDouble(),(i~/columns)*h.toDouble(),w.toDouble(),h.toDouble()),paint);
  }
  await write(recorder,name,w*columns,h*(images.length/columns).ceil());
}
void main(){
  testWidgets('Warm charcoal previews', (tester)async{
    SharedPreferences.setMockInitialValues({});
    AuthService.instance=SampleAccount();
    SubscriptionService.instance.useGateway(SampleStore());
    await PaywallTestSwitch.instance.set(false);
    await SettingsStore.instance.setInAppAlerts(false);
    await SubscriptionService.instance.attachUser('preview');
    await SubscriptionService.instance.refresh();
    final source=Samples();
    final library=LearningRepository(source,openProduct:(_){});
    await tester.runAsync(()async{
      Directory(output).createSync(recursive:true);
      final loader=FontLoader('Manrope');
      for(final weight in ['Medium','SemiBold','Bold','ExtraBold']){loader.addFont(rootBundle.load('assets/fonts/Manrope-$weight.ttf'));}
      await loader.load();
      await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    });
    await tester.pump();
    final lesson=library.all.elementAt(1);
    const symbols=['LGEINDIA','AXISBANK','ASTRAL','TCS','HINDUNILVR','INFY','SBIN','WIPRO','RELIANCE','HDFCBANK','ITC','TATASTEEL','DEMO'];
    for(final symbol in symbols){await StockLogoService.resolve(symbol);}
    Widget tab(int i,Widget body)=>Scaffold(extendBody:true,body:body,bottomNavigationBar:AyreBottomNav(selectedIndex:i,onSelected:(_){}));
    Widget home()=>tab(0,HomeTab(marketData:source,onOpenProfile:(){}));
    Widget profile()=>tab(3,ProfileTab(accountName:'Aarav Shah',marketData:source));
    final screens=<String,Widget Function()>{
      'Home':home,
      'Reports':()=>tab(1,WeeklyReportsTab(marketData:source)),
      'Learn':()=>tab(2,LearnTab(repository:library)),
      'Profile':profile,
      'Settings':()=>const SettingsScreen(),
      'Gauge':home,
      'Logos':()=>Scaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(21),children:[
         AyreCard(child:Wrap(spacing:15,runSpacing:15,children:[for(final s in symbols)AyreInstrumentTile(symbol:s,size:52)])),
         const SizedBox(height:14),const RecommendationRiskReward(rewardRatio:1.5,interactive:false),
         const SizedBox(height:14),const ProgressRing(value:.68),
         const AuthMessage(message:'The email or password is incorrect.'),
      ]))),
      'Daily':()=>const DailyConceptScreen(),
      'Continue':()=>SubjectScreen(subject:lesson.subject),
      'Lesson':()=>LessonScreen(lesson:lesson),
      'Lab':()=>LessonScreen(lesson:library.all.firstWhere((l)=>l.hasLab),lab:true),
      'Saved':()=>const SavedLibrary(),
      'Paywall':()=>const PaywallScreen(),
      'Options':()=>const PaywallScreen(),
      'Question':()=>const OnboardingFlow.preview(),
      'Glossary':()=>const GlossaryScreen(),
      'Login':()=>const LoginScreen(),
      'Register':()=>const RegisterScreen(),
      'Onboarding':()=>const OnboardingFlow.preview(),
      'Sheet':profile,
      'Checklist':()=>ReflectionTool(lesson:library.find('pretrade_checklist')!),
      'Journal':()=>ReflectionTool(lesson:library.find('trade_journal')!),
      'Delete':()=>const DeleteAccountScreen(),
      'Subscription':()=>const SubscriptionStatusScreen(),
      'Practice':()=>const PracticeScreen(),
      'Search':()=>const LearningSearch(),
      'Calculators':()=>const BrowseLessons(calculators:true),
      'Locked':()=>Scaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:const [LockedRecommendationsSection()]))),
      'Reference':()=>tab(2,LearnTab(repository:library)),
      'Tools':()=>tab(2,LearnTab(repository:library)),
      'Letters':()=>const GlossaryScreen(),
      'Weeks':()=>tab(1,WeeklyReportsTab(marketData:source)),
    };
    tester.view.devicePixelRatio=1;
    for(final (mode,w,h,preference,factor) in [
      ('dark',390,844,AppTextSize.standard,1.0),
      ('light',390,844,AppTextSize.standard,1.0),
      ('narrow',340,760,AppTextSize.large,1.6),
      ('contrast',390,844,AppTextSize.standard,1.0),
      ('small',390,844,AppTextSize.compact,1.0),
      ('large',390,844,AppTextSize.large,1.0),
    ]){
      await SettingsStore.instance.setTextSize(preference);
      final scale=AppTextScaler(TextScaler.linear(factor),SettingsStore.instance.textSize);
      final light=mode=='light';final high=mode=='contrast';
      final theme=light?AppTheme.light:high?AppTheme.highContrastDark:AppTheme.dark;
      tester.view.physicalSize=Size(w.toDouble(),h.toDouble());
      var page=1;
      final thumbs=<ui.Image>[];
      for(final entry in screens.entries){
        final name=entry.key;
        if (['small','large'].contains(mode) && !['Home','Learn','Reports','Profile','Settings','Gauge','Logos','Daily'].contains(name)) continue;
        print('$mode $name');
        final key=GlobalKey();
        library.progress.completed.add(library.all.first.id);
        library.progress.visit(lesson.id);
        library.progress.places[lesson.id]=ReadingPlace(lesson.pages[2].id,.5);
        await tester.pumpWidget(RepaintBoundary(key:key,child:AppThemeController(themeMode:light?ThemeMode.light:ThemeMode.dark,setThemeMode:(_){},child:MaterialApp(
          debugShowCheckedModeBanner:false,
          theme:theme,
          builder:(context,child)=>MediaQuery(
            data:MediaQuery.of(context).copyWith(disableAnimations:true,highContrast:high,textScaler:scale,padding:const EdgeInsets.only(top:32,bottom:16),viewPadding:const EdgeInsets.only(top:32,bottom:16)),
            child:LearningScope(repository:library,child:child!)),
          home:entry.value(),
        ))));
        await tester.pump(const Duration(milliseconds:300));
        await tester.runAsync(()=>Future<void>.delayed(Duration(milliseconds:['Gauge','Home','Login','Register','Logos','Onboarding','Question'].contains(name)?260:30)));
        await tester.pump(const Duration(milliseconds:700));await tester.pump();
        if(name=='Checklist'){
          final choice=find.text('Considered').first;
          await Scrollable.ensureVisible(tester.element(choice),alignment:.4);await tester.pumpAndSettle();
          if(mode=='dark') {await tester.tap(choice);await tester.pumpAndSettle();}
        }
        if(name=='Question'){
          tester.widget<PageView>(find.byType(PageView)).controller!.jumpToPage(2);
          await tester.pumpAndSettle();
          showOnboardingExample(tester.element(find.byType(OnboardingFlow)),2);
          await tester.pumpAndSettle();
          final ten=find.text('10%');
          await tester.ensureVisible(ten);await tester.pumpAndSettle();
          await tester.tap(ten);await tester.pumpAndSettle();
        }
        if(['Tools','Reference','Letters','Weeks','Sheet','Gauge'].contains(name)){
          final control=switch(name){
            'Tools'=>find.text('Practice').first,
            'Reference'=>find.text('Reference').first,
            'Letters'=>find.text('A–Z').first,
            'Sheet'=>find.text('Sign out'),
            'Gauge'=>find.text('Risk to reward').first,
            _=>find.textContaining('Jun 2026').hitTestable().first,
          };
          for(int i=0;i<9 && control.hitTestable().evaluate().isEmpty;i++){
            await tester.dragFrom(Offset(w*.55,h*.71),Offset(0,-h*.39));
            await tester.pump(const Duration(milliseconds:700));
          }
          await tester.tap(control);await tester.pumpAndSettle();
          if(name=='Gauge'){
            await tester.dragFrom(Offset(w*.47,h*.72),Offset(0,-h*.42));await tester.pumpAndSettle();
          }
        }
        if(name=='Options'){
          for(int i=0;i<3;i++){await tester.dragFrom(Offset(w*.47,h*.74),Offset(0,-h*.55));await tester.pumpAndSettle();}
        }
        if (['Home','Reports','Settings','Gauge'].contains(name)) {
          for(final rt in tester.renderObjectList<RenderParagraph>(find.byType(RichText))){
            final str=rt.text.toPlainText();
            if(['LG Electronics India','LGEINDIA','Settings','₹98','₹102','₹118','₹122','₹90','1 : 2','Entry','In-app alerts','Reports','Recommendations','2','Potential gain','↑ +₹2.00','Aarav Shah','↑ +20.00%','Published Jun 9, 2026','₹100.00'].contains(str)){
              final spans=<String>[];
              void flatten(InlineSpan span,double parent) {
                if(span is! TextSpan)return;
                final sz=span.style?.fontSize??parent;
                if(span.text!=null && span.text!.isNotEmpty)spans.add('${span.text}@${rt.textScaler.scale(sz).toStringAsFixed(3)}');
                for(final c in span.children??const <InlineSpan>[]){flatten(c,sz);}
              }
              flatten(rt.text,14);
              print('TYPE $mode $name ${spans.join("|")}');
            }
          }
        }
        final boundary=key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        await tester.runAsync(()async{
          final pic=await boundary.toImage(pixelRatio:1);
          if(['Home','Settings','Reports','Gauge'].contains(name)){
            final orig='$output/earlier-$mode-$name.png';
            if(!File(orig).existsSync()){await File('$output/$mode-$name.png').copy(orig);}
            final before=await read(orig);
            await save('Size-change-$mode-$name',[before,pic],columns:2);
            before.dispose();
          }
          await save('$mode-$name',[pic]);
          thumbs.add(pic);
          if(thumbs.length==8 || name==screens.keys.last){
            await save('$mode-$page',thumbs,scale:.70,columns:4);
            await save('gray-$mode-$page',thumbs,scale:.5,columns:4,mono:true);
            page++;
            for(final img in thumbs){img.dispose();}thumbs.clear();
          }
        });
        await tester.pumpWidget(const SizedBox.shrink());await tester.pump(const Duration(seconds:1));
      }
    }
    await tester.runAsync(()async{
      for(final name in ['Home','Reports','Learn','Profile','Settings']){
        final old=await read('build/amoled-preview/standard-$name.png');
        final light=await read('$output/light-$name.png');
        final dark=await read('$output/dark-$name.png');
        final rec=ui.PictureRecorder();final canvas=Canvas(rec);
        canvas.drawColor(const Color(0xff242320),BlendMode.src);
        const labels=['Light','Previous Dark','Updated Dark'];
        for(final (i,snap) in [light,old,dark].indexed){
          final x=14.0+i*404;
          final p=TextPainter(text:TextSpan(text:labels[i],style:const TextStyle(color:Color(0xfff4f0e6),fontFamily:'Manrope',fontWeight:FontWeight.w700,fontSize:18)),textDirection:TextDirection.ltr)..layout();
          p.paint(canvas,Offset(x,17));p.dispose();
          final w=i==1?snap.width/3:snap.width.toDouble();
          canvas.drawImageRect(snap,Rect.fromLTWH(i==1?w:0,0,w,snap.height.toDouble()),Rect.fromLTWH(x,56,390,844),Paint()..filterQuality=FilterQuality.medium);
          snap.dispose();
        }
        await write(rec,'Before-after-$name',1226,914);
      }
      final boards=<String,List<String>>{
        'Text-sizes':['small-Settings','dark-Settings','large-Settings'],
        'Overview':['dark-Home','dark-Reports','dark-Learn','dark-Profile'],
        'Choices':['dark-Settings','dark-Options','dark-Question'],
        'Gauge-and-logos':['dark-Gauge','dark-Logos'],
        for(final name in screens.keys)'compare-$name':['light-$name','dark-$name','contrast-$name'],
      };
      for(final entry in boards.entries){
        final pics=[for(final name in entry.value)await read('$output/$name.png')];
        await save(entry.key,pics,columns:pics.length);
        for(final img in pics){img.dispose();}
      }
    });
    library.dispose();await tester.pump(const Duration(seconds:15));
  },timeout:const Timeout(Duration(minutes:7)));
}
