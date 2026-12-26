import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_i18n/flutter_i18n.dart';
import 'package:url_launcher/url_launcher.dart';

class MyCareersPage extends StatefulWidget {
  const MyCareersPage({super.key, required this.title});

  final String title;

  @override
  State<MyCareersPage> createState() => _MyCareersPageState();
}

class _MyCareersPageState extends State<MyCareersPage> {
  @override
  Widget build(BuildContext context) {
    // list tile text style that match light dark mode of system
    final TextStyle optionTextStyle = TextStyle(
        color: const CupertinoDynamicColor.withBrightness(
      color: CupertinoColors.black,
      darkColor: CupertinoColors.white,
    ).resolveFrom(context));
    return AdaptiveScaffold(
      appBar: AdaptiveAppBar(title: widget.title),
      backgroundColor:
          CupertinoColors.systemGroupedBackground.resolveFrom(context),
      body: SafeArea(
          child: CustomScrollView(
        // A list of sliver widgets.
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                CupertinoListSection.insetGrouped(
                  header: Text(FlutterI18n.translate(context, "careers.cei"),
                      style: optionTextStyle),
                  footer: Text(
                      FlutterI18n.translate(context, "careers.cei-message"),
                      style: optionTextStyle),
                  children: <CupertinoListTile>[
                    CupertinoListTile.notched(
                      title: Text(
                          FlutterI18n.translate(
                              context, "careers.career-liaisons"),
                          style: optionTextStyle),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _launchURL(
                          'https://www.qc.cuny.edu/academics/cei/career-meet-the-team/'),
                    ),
                    CupertinoListTile.notched(
                      title: Text(
                          FlutterI18n.translate(
                              context, "careers.upcoming-workshops-events"),
                          style: optionTextStyle),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _launchURL(
                          'https://www.qc.cuny.edu/academics/cei/next-workshop/'),
                    ),
                    CupertinoListTile.notched(
                      title: Text(
                          FlutterI18n.translate(context, "careers.join-hireqc"),
                          style: optionTextStyle),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _launchURL(
                          'https://queenscollege-csm.symplicity.com/'),
                    ),
                    CupertinoListTile.notched(
                      title: Text(
                          FlutterI18n.translate(context, "button.learn-more"),
                          style: optionTextStyle),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () =>
                          _launchURL('https://www.qc.cuny.edu/academics/cei/'),
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  header: Text(FlutterI18n.translate(context, "careers.cdc"),
                      style: optionTextStyle),
                  footer: Text(
                      FlutterI18n.translate(context, "careers.cdc-message"),
                      style: optionTextStyle),
                  children: <CupertinoListTile>[
                    CupertinoListTile.notched(
                      title: Text(
                          FlutterI18n.translate(
                              context, "careers.upcoming-workshops-events"),
                          style: optionTextStyle),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _launchURL('https://linktr.ee/qcareers'),
                    ),
                    CupertinoListTile.notched(
                      title: Text(
                          FlutterI18n.translate(
                              context, "careers.join-mailing-list"),
                          style: optionTextStyle),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _launchURL(
                          'https://docs.google.com/forms/d/e/1FAIpQLScBS5SX3wWDiSbFHfKDgXY7PgZ45TmnwRYMfTFIEJOdgNWjHA/viewform'),
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  header: Text(FlutterI18n.translate(context, "careers.ee"),
                      style: optionTextStyle),
                  footer: Text(
                      FlutterI18n.translate(context, "careers.ee-message"),
                      style: optionTextStyle),
                  children: <CupertinoListTile>[
                    CupertinoListTile.notched(
                      title: Text(
                          FlutterI18n.translate(context, "button.learn-more"),
                          style: optionTextStyle),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () =>
                          _launchURL('https://www.qc.cuny.edu/academics/ee/'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      )),
    );
  }
}

Future<void> _launchURL(String url) async {
  final Uri uri = Uri.parse(url);
  // launch in web browser, new window
  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    throw Exception('Could not launch $url');
  }
}
