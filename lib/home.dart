import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_i18n/flutter_i18n.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:quick_actions/quick_actions.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'adaptive_layout.dart';
import 'adaptive_route.dart';
import 'chatknights.dart';
import 'map.dart';
import 'options.dart';
import 'dept/tutoring.dart';
import 'dept/transfer.dart';
import 'dept/student_life.dart';
import 'dept/directory.dart';
import 'dept/calendar.dart';
import 'dept/library.dart';
import 'dept/careers.dart';
import 'dept/advising.dart';
import 'dept/shuttle_map.dart';
import 'dept/news.dart';

class _TabInfo {
  const _TabInfo(this.title, this.symbol, this.cupertinoIcon, this.icon);
  final String title;
  final String symbol;
  final IconData cupertinoIcon;
  final IconData icon;
}

class CupertinoTabBarDemo extends StatefulWidget {
  const CupertinoTabBarDemo({super.key});

  @override
  State<CupertinoTabBarDemo> createState() => _CupertinoTabBarDemoState();
}

class _CupertinoTabBarDemoState extends State<CupertinoTabBarDemo> {
  final _navigatorKeys = List.generate(4, (_) => GlobalKey<NavigatorState>());
  final _visitedTabs = <int>{0};
  int _currentTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final tabInfo = [
      _TabInfo(
        FlutterI18n.translate(context, "home.discover"),
        'square.stack.3d.up',
        CupertinoIcons.layers_alt,
        Icons.dashboard_outlined,
      ),
      _TabInfo(
        FlutterI18n.translate(context, "home.chat"),
        'bubble.left.and.bubble.right',
        CupertinoIcons.chat_bubble_text,
        Icons.chat_bubble_outline,
      ),
      _TabInfo(
        FlutterI18n.translate(context, "home.map"),
        'map',
        CupertinoIcons.map,
        Icons.map_outlined,
      ),
      _TabInfo(
        FlutterI18n.translate(context, "home.me"),
        'person.crop.circle',
        CupertinoIcons.profile_circled,
        Icons.account_circle_outlined,
      ),
    ];
    // set system navigation bar color and icon brightness for android
    var mySystemTheme =
        MediaQuery.of(context).platformBrightness == Brightness.light
            ? SystemUiOverlayStyle.dark.copyWith(
                systemNavigationBarColor:
                    CupertinoTheme.of(context).barBackgroundColor,
                systemNavigationBarIconBrightness: Brightness.dark,
              )
            : SystemUiOverlayStyle.light.copyWith(
                systemNavigationBarColor:
                    CupertinoTheme.of(context).barBackgroundColor,
                systemNavigationBarIconBrightness: Brightness.light,
              );
    SystemChrome.setSystemUIOverlayStyle(mySystemTheme);

    return WillPopScope(
      // forbidden swipe in iOS(my ThemeData(platform: TargetPlatform.iOS,) from onboarding.dart)
      onWillPop: () async {
        if (Navigator.of(context).userGestureInProgress) {
          return false;
        }
        final navigator = _navigatorKeys[_currentTabIndex].currentState;
        if (navigator != null && await navigator.maybePop()) return false;
        return true;
      },
      child: DefaultTextStyle(
        style: DefaultTextStyle.of(context).style.copyWith(fontSize: 17),
        child: AdaptiveScaffold(
          // An empty app bar enables the native scaffold without adding a
          // second toolbar above the active tab's own app bar.
          appBar:
              PlatformInfo.isIOS26OrHigher() ? const AdaptiveAppBar() : null,
          backgroundColor: PlatformInfo.isIOS26OrHigher()
              ? duoBackgroundColor(context)
              : null,
          resizeToAvoidBottomInset: false,
          extendBody: _currentTabIndex == 2 &&
              PlatformInfo.isIOS26OrHigher() &&
              MediaQuery.orientationOf(context) == Orientation.landscape &&
              hasVerticalSystemBar(MediaQuery.viewPaddingOf(context)),
          bottomNavigationBar: AdaptiveBottomNavigationBar(
            useNativeBottomBar: true,
            selectedIndex: _currentTabIndex,
            items: [
              for (final tabInfo in tabInfo)
                AdaptiveNavigationDestination(
                  label: tabInfo.title,
                  icon: PlatformInfo.isIOS26OrHigher()
                      ? tabInfo.symbol
                      : PlatformInfo.isIOS
                          ? tabInfo.cupertinoIcon
                          : tabInfo.icon,
                ),
            ],
            onTap: (tappedIndex) {
              if (_currentTabIndex == 0 && tappedIndex == 0) {
                _navigatorKeys[0].currentState?.maybePop();
              }
              setState(() {
                _currentTabIndex = tappedIndex;
                _visitedTabs.add(tappedIndex);
              });
            },
          ),
          body: Padding(
            padding: EdgeInsets.only(
              bottom: _currentTabIndex != 2 && _currentTabIndex != 3
                  ? nativeBottomBarInset(context)
                  : 0,
            ),
            child: IndexedStack(
              index: _currentTabIndex,
              children: [
                for (var index = 0; index < tabInfo.length; index++)
                  if (_visitedTabs.contains(index))
                    TickerMode(
                      enabled: index == _currentTabIndex,
                      child: Navigator(
                        key: _navigatorKeys[index],
                        onGenerateRoute: (_) => adaptivePageRoute<void>(
                          builder: (context) => _CupertinoDemoTab(
                            title: tabInfo[index].title,
                            index: index,
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CupertinoDemoTab extends StatelessWidget {
  const _CupertinoDemoTab({
    required this.title,
    required this.index,
  });

  final String title;
  final int index;

  @override
  Widget build(BuildContext context) {
    if (index == 0) {
      return MyHomePage(title: title);
    } else if (index == 1) {
      return const MyChatPage();
    } else if (index == 2) {
      return MyMapPage(title: title);
    } else if (index == 3) {
      return MyOptionsPage(title: title);
    } else {
      return const Text(
        '\n\n\n\nempty tab',
        textAlign: TextAlign.center,
      );
    }
  }
}

/// This is the stateless widget that the main application instantiates.
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  Future<String> _role = Future<String>.value('current');

  void _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      throw Exception('Could not launch $url');
    }
  }

  void _showTimesheetActionSheet(BuildContext context) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        title: Text(FlutterI18n.translate(context, "home.timesheet")),
        message: Text(FlutterI18n.translate(context, "timesheet.message")),
        cancelButton: CupertinoActionSheetAction(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(FlutterI18n.translate(context, "button.cancel")),
        ),
        actions: <CupertinoActionSheetAction>[
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _launchURL('https://apps.qc.cuny.edu/hr_assist/hrlogon.aspx');
            },
            child: Text(FlutterI18n.translate(context, "timesheet.hr")),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _launchURL('https://apps.qc.cuny.edu/pr_assist/prlogon.aspx');
            },
            child: Text(FlutterI18n.translate(context, "timesheet.pr")),
          ),
          CupertinoActionSheetAction(
            isDefaultAction: true,
            onPressed: () {
              Navigator.pop(context);
              _launchURL(
                  'https://support.qc.cuny.edu/support/solutions/articles/15000055324');
            },
            child:
                Text(FlutterI18n.translate(context, "timesheet.how-to-access")),
          ),
        ],
      ),
    );
  }

  void _showCounselingActionSheet(BuildContext context) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        title: Text(FlutterI18n.translate(context, "home.counseling")),
        message: Text(FlutterI18n.translate(context, "counseling.message")),
        cancelButton: CupertinoActionSheetAction(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(FlutterI18n.translate(context, "button.cancel")),
        ),
        actions: <CupertinoActionSheetAction>[
          CupertinoActionSheetAction(
            isDefaultAction: true,
            onPressed: () {
              Navigator.pop(context);
              _launchURL('mailto:CounselingServices@qc.cuny.edu');
            },
            child: Text(FlutterI18n.translate(
                context, "counseling.make-an-appointment")),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _launchURL('https://www.qc.cuny.edu/cs/');
            },
            child: Text(FlutterI18n.translate(context, "button.learn-more")),
          ),
        ],
      ),
    );
  }

  void _showPrintingActionSheet(BuildContext context) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        title: Text(FlutterI18n.translate(context, "home.printing")),
        message: Text(FlutterI18n.translate(context, "printing.message")),
        cancelButton: CupertinoActionSheetAction(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(FlutterI18n.translate(context, "button.cancel")),
        ),
        actions: <CupertinoActionSheetAction>[
          CupertinoActionSheetAction(
            isDefaultAction: true,
            onPressed: () {
              Navigator.pop(context);
              _launchURL('https://qcprint.qc.cuny.edu/myprintcenter/#');
            },
            child: Text(
                FlutterI18n.translate(context, "printing.upload-documents")),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _launchURL(
                  'https://www.qc.cuny.edu/its/wp-content/uploads/sites/16/2022/08/QC-Printing-and-Copying.pdf');
            },
            child: Text(FlutterI18n.translate(context, "button.learn-more")),
          ),
        ],
      ),
    );
  }

  void _showShuttleActionSheet(BuildContext context) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        title: Text(FlutterI18n.translate(context, "home.shuttle")),
        message: Text(FlutterI18n.translate(context, "shuttle.message")),
        cancelButton: CupertinoActionSheetAction(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(FlutterI18n.translate(context, "button.cancel")),
        ),
        actions: <CupertinoActionSheetAction>[
          CupertinoActionSheetAction(
            /// This parameter indicates the action would be a default
            /// default behavior, turns the action's text to bold text.
            isDefaultAction: true,
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                adaptivePageRoute(
                  builder: (context) => MyShuttleMapPage(
                      title: FlutterI18n.translate(
                          context, "shuttle.shuttle-map")),
                  title: FlutterI18n.translate(context, "shuttle.shuttle-map"),
                  fullscreenDialog: true,
                ),
              );
            },
            child:
                Text(FlutterI18n.translate(context, "shuttle.real-time-map")),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _launchURL(
                  'https://www.calendarwiz.com/mobile.html?crd=queenscollege&nolognavbar=1&cid[]=255008#');
            },
            child: Text(FlutterI18n.translate(context, "shuttle.schedule")),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _launchURL('https://www.qc.cuny.edu/a/shuttle/');
            },
            child: Text(FlutterI18n.translate(context, "button.learn-more")),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> iconListCurrent = [];
  final List<Map<String, dynamic>> iconList = [
    {
      'icon': CupertinoIcons.square_arrow_right,
      'name': 'admissions',
      'url': 'https://www.qc.cuny.edu/admissions/',
      'role': ['prospective'],
    },
    {
      'icon': CupertinoIcons.arrow_right_arrow_left,
      'name': 'transfer',
      'url': 'https://queensknights.com/index.aspx',
      'role': ['prospective'],
    },
    {
      'icon': CupertinoIcons.clock_fill,
      'name': 'timesheet',
      'url': 'https://www.qc.cuny.edu/a/staff/',
      'role': ['faculty'],
    },
    {
      'icon': CupertinoIcons.text_badge_checkmark,
      'name': 'advising',
      'url': 'https://www.qc.cuny.edu/aac/',
      'role': ['current', 'prospective'],
    },
    {
      'icon': CupertinoIcons.book,
      'name': 'tutoring',
      'url': 'https://www.qc.cuny.edu/academics/qclc/#tutoring',
      'role': ['current'],
    },
    {
      'icon': CupertinoIcons.rectangle_stack_fill_badge_person_crop,
      'name': 'careers',
      'url': 'https://www.qc.cuny.edu/academics/cei/',
      'role': ['current', 'prospective'],
    },
    {
      'icon': CupertinoIcons.tickets,
      'name': 'scholarships',
      'url': 'https://www.qc.cuny.edu/academics/ohs/',
      'role': ['current', 'prospective'],
    },
    {
      'icon': CupertinoIcons.rectangle_3_offgrid,
      'name': 'student-life',
      'url': 'https://www.qc.cuny.edu/sl/',
      'role': ['current', 'prospective'],
    },
    {
      'icon': CupertinoIcons.chat_bubble_2,
      'name': 'counseling',
      'url': 'https://www.qc.cuny.edu/cs/',
      'role': ['current'],
    },
    {
      'icon': CupertinoIcons.bookmark,
      'name': 'library',
      'url': 'https://library.qc.cuny.edu/',
      'role': ['current', 'faculty'],
    },
    {
      'icon': CupertinoIcons.printer,
      'name': 'printing',
      'url': 'https://qcprint.qc.cuny.edu/myprintcenter/#',
      'role': ['current', 'faculty'],
    },
    {
      'icon': CupertinoIcons.calendar,
      'name': 'calendar',
      'url':
          'https://www.calendarwiz.com/mobile.html?crd=queenscollege&nolognavbar=1&cid[]=all#',
      'role': ['current', 'prospective', 'faculty'],
    },
    {
      'icon': CupertinoIcons.phone,
      'name': 'directory',
      'url': 'https://www.qc.cuny.edu/directory/',
      'role': ['current', 'prospective', 'faculty'],
    },
    {
      'icon': CupertinoIcons.news_solid,
      'name': 'news',
      'url': 'https://www.theknightnews.com/',
      'role': ['current', 'prospective', 'faculty'],
    },
    {
      'icon': CupertinoIcons.sportscourt,
      'name': 'sports',
      'url': 'https://queensknights.com/index.aspx',
      'role': ['current', 'prospective', 'faculty'],
    },
  ];

  Future getCurrentIconList() async {
    _role.then((String result) {
      iconListCurrent = [];
      for (var i = 0; i < iconList.length; i++) {
        if (iconList[i]['role'].contains(result)) {
          iconListCurrent.add(iconList[i]);
        }
      }
    });
  }

  // String shortcut = 'no action set';
  @override
  void initState() {
    super.initState();

    _role = _prefs.then((SharedPreferences prefs) {
      return prefs.getString('role') ?? 'current';
    });
    getCurrentIconList();

    const QuickActions quickActions = QuickActions();
    quickActions.initialize((String shortcutType) {
      setState(() {
        if (shortcutType == 'action_printing') {
          // shortcut = 'action one';
          _launchURL('https://qcprint.qc.cuny.edu/myprintcenter/#');
        } else if (shortcutType == 'action_tutoring') {
          // shortcut = 'action two';
          Navigator.push(
            context,
            adaptivePageRoute(
                builder: (context) => MyTutoringPage(
                    title: FlutterI18n.translate(context, "home.tutoring")),
                title: FlutterI18n.translate(context, "home.tutoring")),
          );
        }
      });
    });

    quickActions.setShortcutItems(<ShortcutItem>[
      const ShortcutItem(
        type: 'action_printing',
        localizedTitle: "Printing",
      ),
      const ShortcutItem(type: 'action_tutoring', localizedTitle: "Tutoring"),
    ]).then((void _) {
      setState(() {
        // if (shortcut == 'no action set') {
        //   shortcut = 'actions ready';
        // }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    // if landscape, show 5 icons per row; if portrait, show 3 icons per row
    final columnCount =
        MediaQuery.of(context).orientation == Orientation.landscape ? 5 : 3;

    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(title: 'GoKnights'),
      backgroundColor:
          PlatformInfo.isIOS26OrHigher() ? duoBackgroundColor(context) : null,
      body: SafeArea(
        child: AnimationLimiter(
          child: LayoutBuilder(builder: (context, constraints) {
            final rowCount = (iconListCurrent.length / columnCount).ceil();
            final minRowHeight =
                82 + MediaQuery.textScalerOf(context).scale(20) * 2;
            final fittedRowHeight =
                rowCount == 0 ? 0.0 : constraints.maxHeight / rowCount;
            return GridView.count(
              crossAxisCount: columnCount,
              mainAxisExtent: columnCount == 3 && rowCount > 0
                  ? (fittedRowHeight < minRowHeight
                      ? minRowHeight
                      : fittedRowHeight)
                  : null,
              children: List.generate(
                iconListCurrent.length,
                (int index) {
                  return AnimationConfiguration.staggeredGrid(
                    position: index,
                    duration: const Duration(milliseconds: 375),
                    columnCount: columnCount,
                    child: ScaleAnimation(
                      child: FadeInAnimation(
                        child: Container(
                          // margin: const EdgeInsets.all(10),
                          color: const CupertinoDynamicColor.withBrightness(
                            color: CupertinoColors.white,
                            darkColor: CupertinoColors.black,
                          ).resolveFrom(context),
                          child: CupertinoButton(
                            onPressed: () {
                              if (iconListCurrent[index]['name'] ==
                                  'transfer') {
                                Navigator.push(
                                  context,
                                  adaptivePageRoute(
                                      builder: (context) => MyTransferPage(
                                          title: FlutterI18n.translate(
                                              context, "home.transfer")),
                                      title: FlutterI18n.translate(
                                          context, "home.transfer")),
                                );
                              } else if (iconListCurrent[index]['name'] ==
                                  'tutoring') {
                                Navigator.push(
                                  context,
                                  adaptivePageRoute(
                                      builder: (context) => MyTutoringPage(
                                          title: FlutterI18n.translate(
                                              context, "home.tutoring")),
                                      title: FlutterI18n.translate(
                                          context, "home.tutoring")),
                                );
                              } else if (iconListCurrent[index]['name'] ==
                                  'directory') {
                                Navigator.push(
                                  context,
                                  adaptivePageRoute(
                                      builder: (context) => MyDirectoryPage(
                                          title: FlutterI18n.translate(
                                              context, "home.directory")),
                                      title: FlutterI18n.translate(
                                          context, "home.directory")),
                                );
                              } else if (iconListCurrent[index]['name'] ==
                                  'calendar') {
                                Navigator.push(
                                  context,
                                  adaptivePageRoute(
                                      builder: (context) => MyCalendarPage(
                                          title: FlutterI18n.translate(
                                              context, "home.calendar")),
                                      title: FlutterI18n.translate(
                                          context, "home.calendar")),
                                );
                              } else if (iconListCurrent[index]['name'] ==
                                  'library') {
                                Navigator.push(
                                  context,
                                  adaptivePageRoute(
                                      builder: (context) => MyLibraryPage(
                                          title: FlutterI18n.translate(
                                              context, "home.library")),
                                      title: FlutterI18n.translate(
                                          context, "home.library")),
                                );
                              } else if (iconListCurrent[index]['name'] ==
                                  'advising') {
                                Navigator.push(
                                  context,
                                  adaptivePageRoute(
                                      builder: (context) => MyAdvisingPage(
                                          title: FlutterI18n.translate(
                                              context, "home.advising")),
                                      title: FlutterI18n.translate(
                                          context, "home.advising")),
                                );
                              } else if (iconListCurrent[index]['name'] ==
                                  'careers') {
                                Navigator.push(
                                  context,
                                  adaptivePageRoute(
                                      builder: (context) => MyCareersPage(
                                          title: FlutterI18n.translate(
                                              context, "home.careers")),
                                      title: FlutterI18n.translate(
                                          context, "home.careers")),
                                );
                              } else if (iconListCurrent[index]['name'] ==
                                  'student-life') {
                                Navigator.push(
                                  context,
                                  adaptivePageRoute(
                                      builder: (context) => MyStudentLifePage(
                                          title: FlutterI18n.translate(
                                              context, "home.student-life")),
                                      title: FlutterI18n.translate(
                                          context, "home.student-life")),
                                );
                              } else if (iconListCurrent[index]['name'] ==
                                  'news') {
                                Navigator.push(
                                  context,
                                  adaptivePageRoute(
                                      builder: (context) => MyNewsPage(
                                          title: FlutterI18n.translate(
                                              context, "home.news")),
                                      title: FlutterI18n.translate(
                                          context, "home.news")),
                                );
                              } else if (iconListCurrent[index]['name'] ==
                                  'timesheet') {
                                _showTimesheetActionSheet(context);
                              } else if (iconListCurrent[index]['name'] ==
                                  'counseling') {
                                _showCounselingActionSheet(context);
                              } else if (iconListCurrent[index]['name'] ==
                                  'shuttle') {
                                _showShuttleActionSheet(context);
                              } else if (iconListCurrent[index]['name'] ==
                                  'printing') {
                                _showPrintingActionSheet(context);
                              } else {
                                _launchURL(iconListCurrent[index]['url']);
                              }
                            },
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // if name is student life, show SA logo
                                iconListCurrent[index]['name'] == 'student-life'
                                    ? SvgPicture.asset(
                                        'assets/icon/SALogo.svg',
                                        height: 50,
                                        semanticsLabel: 'SA Logo',
                                      )
                                    : Icon(
                                        iconListCurrent[index]['icon'],
                                        size: 50,
                                        color: const Color(0xFFE71939),
                                      ),
                                // wrap text in FittedBox to prevent overflow
                                FittedBox(
                                  fit: BoxFit.fitWidth,
                                  child: Text(
                                    FlutterI18n.translate(context,
                                        'home.${iconListCurrent[index]['name']}'),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      color: Color(0xFFE71939),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ),
      ),
    );
  }
}
