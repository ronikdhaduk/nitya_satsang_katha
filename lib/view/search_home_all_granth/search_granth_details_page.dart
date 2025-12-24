import 'package:flutter/material.dart';
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:provider/provider.dart';

import '../../component/app_bar_controller/app_bar_controller.dart';
import '../../component/expandable_fab_widget.dart';
import '../../component/html_highlighter_provider.dart';
import '../../component/html_text_highlighter.dart';
import '../../utils/app_color_const.dart';
import '../../utils/enums.dart';
import '../../utils/utils.dart';
import '../../view_model/search_home_all_granth/search_home_all_grantha_view_model.dart';

class SearchGranthDetailsPage extends StatefulWidget {
  const SearchGranthDetailsPage({super.key});

  @override
  State<SearchGranthDetailsPage> createState() => _SearchGranthDetailsPageState();
}

class _SearchGranthDetailsPageState extends State<SearchGranthDetailsPage> with TickerProviderStateMixin, AppBarControllerMixin {
  double fontSize = 16.0;
  TextAlign textAlign = TextAlign.justify;

  @override
  void initState() {
    super.initState();
    initAppBarController();

    Future.delayed(Duration.zero, () {
      if (!mounted) return;
      try {
        final model = Provider.of<SearchHomeAllGranthaViewModel>(context, listen: false);
        model.currentPage();
      } catch (e) {
        debugPrint("Provider error: $e");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SearchHomeAllGranthaViewModel>(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: SlideTransition(
          position: offsetAnimation,
          child: AppBar(
            backgroundColor: AppColorConst.primaryColor,
            foregroundColor: Colors.white,
            title: Text(
              provider.title,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              Visibility(
                visible: provider.previousPage != -1,
                child: Builder(builder: (context) {
                  final isTablet = MediaQuery.of(context).size.width > 600;
                  return IconButton(
                    onPressed: () {
                      provider.goToPreviousPage();
                    },
                    icon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.arrow_back_ios),
                        if (isTablet) SizedBox(width: 8),
                        if (isTablet)
                          Text(
                            "Previous Page",
                            style: TextStyle(color: Colors.white),
                          )
                      ],
                    ),
                  );
                }),
              ),
              SizedBox(width: 5),
              Visibility(
                visible: provider.nextPage != provider.totalMainIndex,
                child: Builder(builder: (context) {
                  final isTablet = MediaQuery.of(context).size.width > 600;
                  return IconButton(
                    onPressed: () {
                        provider.goToNextPage();
                    },
                    icon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isTablet)
                          Text(
                            "Next Page",
                            style: TextStyle(color: Colors.white),
                          ),
                        if (isTablet) SizedBox(width: 8),
                        Icon(Icons.arrow_forward_ios),
                      ],
                    ),
                  );
                }),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Visibility(
                  visible: provider.nextPage == provider.totalMainIndex,
                  child: Text("No Next Page"),
                ),
              ),
            ],
          ),
        ),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: toggleAppBar,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  top: showAppBar ? kToolbarHeight + MediaQuery.of(context).padding.top : 0,
                  left: 8,
                  right: 8,
                  bottom: 8,
                ),
                child: Consumer<SearchHomeAllGranthaViewModel>(
                  builder: (context, value, child) {
                    switch (value.subIndexDescriptionData.status) {
                      case Status.loading:
                        return Center(
                          child: CircularProgressIndicator(
                            color: AppColorConst.primaryColor,
                          ),
                        );
                      case Status.completed:
                        return Builder(
                          builder: (context) {
                            // final subIndexMap = value.subIndexDescriptionData.data;
                            //
                            // if (subIndexMap == null || subIndexMap.isEmpty) {
                            //   return Center(child: Text("No data available"));
                            // }
                            //
                            // final subIndexEntry = subIndexMap.entries.first;
                            // final title = subIndexEntry.value.title ?? "";
                            // final descriptions = subIndexEntry.value.descriptions ?? [];
                            final subIndexMap = value.subIndexDescriptionData.data;

                            if (subIndexMap == null || subIndexMap.isEmpty) {
                              return Center(child: Text("No data available"));
                            }

                            final subIndexEntry = subIndexMap.entries.first;
                            final descriptions = subIndexEntry.value.descriptions ?? [];
                            final title = descriptions.isNotEmpty
                                ? descriptions.first.title ?? ""
                                : "";
                            return SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    height: 20,
                                  ),
                                  // SelectableText( Utils.htmlToPlainText(text: htmlString) ),
                                  Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            title,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 2,
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: AppColorConst.primaryColor,
                                            ),
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            IconButton(
                                              onPressed: () {
                                                value.isFavoriteApi(context: context);
                                              },
                                              icon: Icon(
                                                subIndexEntry.value.isFavourite == 1 ? Icons.bookmark : Icons.bookmark_border,
                                                color: AppColorConst.primaryColor,
                                              ),
                                            ),
                                            PopupMenuButton<String>(
                                              icon: Icon(Icons.more_vert, color: AppColorConst.primaryColor,),
                                              onSelected: (value) {
                                                if (value == 'download') {
                                                  Utils.downloadWithHttp(context: context, url: subIndexEntry.value.pdfUrl ?? "",);
                                                } else if (value == 'share') {
                                                  Utils.sharePdf(pdfUrl: subIndexEntry.value.pdfUrl ?? "");
                                                }
                                              },
                                              itemBuilder: (context) => [
                                                PopupMenuItem(
                                                  value: 'download',
                                                  child: Row(
                                                    children: [
                                                      Icon(Icons.download, color: AppColorConst.primaryColor,),
                                                      SizedBox(width: 10),
                                                      Text("Download PDF", style: TextStyle(color: AppColorConst.primaryColor,),),
                                                    ],
                                                  ),
                                                ),
                                                PopupMenuItem(
                                                  value: 'share',
                                                  child: Row(
                                                    children: [
                                                      Icon(Icons.share, color: AppColorConst.primaryColor,),
                                                      SizedBox(width: 10),
                                                      Text("Share PDF", style: TextStyle(color: AppColorConst.primaryColor,),),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            )
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  ListView.builder(
                                    itemCount: descriptions.length,
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    padding: EdgeInsets.zero,
                                    itemBuilder: (context, index) {
                                      // String cleanHtml = descriptions[index].replaceAll(RegExp(r"font-size:\s*\d+(\.\d+)?pt;?"), "");
                                      String cleanHtml = descriptions[index].description!
                                          .replaceAll(RegExp(r"font-size:\s*\d+(\.\d+)?pt;?"), "")
                                          .replaceAll(RegExp(r"text-align\s*:\s*[a-zA-Z\-]+;?"), "");
                                      final safeIndex = (value.subIndexData != null &&
                                          value.subIndexData.isNotEmpty)
                                          ? (value.nextBtn ?? 0)
                                          : 0;

                                      final safeId = (value.subIndexData != null &&
                                          value.subIndexData.isNotEmpty)
                                          ? value.subIndexData[safeIndex].id
                                          : '0';
                                      return HtmlTextHighlighterStateless(
                                        key: ValueKey('highlighter_${index}_${safeId}'),
                                        // key: ValueKey('highlighter_${index}_${value.subIndexData[value.nextBtn].id}'),
                                        htmlText: cleanHtml,
                                        textSize: fontSize,
                                        textAlign: textAlign,
                                        // documentKey: 'document_${index}_${value.subIndexData[value.nextBtn].id}',
                                        documentKey: 'document_${index}_${safeId}',
                                      );
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      case Status.error:
                        return Center(
                          child: Text(value.subIndexDescriptionData.message.toString()),
                        );
                      default:
                        return SizedBox.shrink();
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Visibility(
          visible: showAppBar,
          child: BottomAppBar(
        color: Colors.transparent,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Visibility(
              visible: provider.nextBtn > 0,
              child: ElevatedButton.icon(
                onPressed: provider.nextBtnDec,
                icon: Icon(
                  Icons.arrow_back_ios,
                  color: AppColorConst.primaryColor,
                ),
                label: Text(
                  "Previous",
                  style: TextStyle(
                    color: AppColorConst.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Visibility(
              visible: provider.nextBtn < provider.totalSubIndex,
              child: ElevatedButton(
                onPressed: provider.nextBtnInc,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Next",
                      style: TextStyle(
                        color: AppColorConst.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: AppColorConst.primaryColor,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      )),
      floatingActionButton: Visibility(
        visible: showAppBar,
          child: ReusableExpandableFab(
        fontSize: fontSize,
        onFontSizeChanged: (newSize) {
          setState(() => fontSize = newSize);
          final provider = context.read<HtmlHighlighterProvider>();
          provider.updateTextSize(newSize);
        },
        textAlign: textAlign,
        textAlignChanged: (align) {
          setState(() {
            textAlign = align;
          });
          final provider = context.read<HtmlHighlighterProvider>();
          provider.updateTextAlign(align);
        },
      )),
      floatingActionButtonLocation: ExpandableFab.location,
    );
  }
}
