import 'package:flutter/material.dart';
// import 'package:nitya_satsang_katha/models/grantha_models/fetch_grantha_data_model_class.dart';
import 'package:nitya_satsang_katha/utils/enums.dart';
import 'package:nitya_satsang_katha/view/search_home_all_granth/search_granth_details_page.dart';
import 'package:nitya_satsang_katha/view_model/search_home_all_granth/search_home_all_grantha_view_model.dart';
import 'package:provider/provider.dart';

import '../../models/all_grantha/all_fetch_grantha_data_model.dart';
import '../../utils/app_color_const.dart';
import '../../utils/utils.dart';
import '../../view_model/grantha_view_model/grantha_view_model.dart';

class SearchSubIndexListingPage extends StatefulWidget {
  final String title;
  final String granthaId;
  final int mainIndexId;
  final int index;
  final int mainIndex;
  final List<SubIndex> subIndexSearch;
  final List<MainIndex> mainIndexSearch;

  const SearchSubIndexListingPage(
      {super.key, required this.title, required this.mainIndex, required this.index, required this.mainIndexId, required this.subIndexSearch, required this.mainIndexSearch, required this.granthaId});

  @override
  State<SearchSubIndexListingPage> createState() => _SearchSubIndexListingPageState();
}

class _SearchSubIndexListingPageState extends State<SearchSubIndexListingPage> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<GranthaViewModel>(context, listen: false);
      provider.hideDataApi(mainIndexID: widget.mainIndexId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<GranthaViewModel>(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColorConst.primaryColor,
        foregroundColor: Colors.white,
        title: Text(
          widget.title,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Text(
            "Show Hidden",
            style: TextStyle(fontSize: 18),
          ),
          Switch(
              value: (provider.hideData.data?.isNotEmpty ?? false) ? provider.showHiddenSwitch : false,
              onChanged: (value) {
                if (provider.hideData.data?.isNotEmpty ?? false) {
                  provider.isShowHiddenSwitch(value);
                } else {
                  Utils.showToastErrorMessage("No Hidden Data Found!", context);
                }
              }),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Consumer<GranthaViewModel>(
              builder: (context, value, child) {
                switch (value.fetchGranthaData.status) {
                  case Status.loading:
                    return Center(
                        child: CircularProgressIndicator(
                      color: AppColorConst.primaryColor,
                    ));
                  case Status.completed:
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        // itemCount: value.fetchGranthaData.data?[widget.mainIndex].mainIndex?[widget.index].subIndex?.length ?? 0,
                        itemCount: value.fetchGranthaData.data?[widget.mainIndex].mainIndex?[widget.index].subIndexData?.length ?? 0,
                        itemBuilder: (context, subIndex) {
                          // final subIndexData = value.fetchGranthaData.data?[widget.mainIndex].mainIndex?[widget.index].subIndex?[subIndex];
                          final subIndexData = value.fetchGranthaData.data?[widget.mainIndex].mainIndex?[widget.index].subIndexData?[subIndex];
                          return Card(
                            child: ListTile(
                              contentPadding: EdgeInsets.symmetric(horizontal: 8.0),
                              dense: true,
                              title: Text(
                                subIndexData?.name ?? "",
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColorConst.primaryColor),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                    splashColor: Colors.transparent,
                                    highlightColor: Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () {
                                      provider.toggleVisibilityApi(subIndexID: subIndexData?.id ?? 0, isFetchGranthaData: true, mainIndexID: widget.mainIndexId, granthaId: widget.granthaId);
                                    },
                                    child: Chip(
                                      label: Text(
                                        'Hide',
                                        style: TextStyle(color: AppColorConst.primaryColor),
                                      ),
                                      backgroundColor: AppColorConst.hideBgColor,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.all(Radius.circular(8)),
                                        side: BorderSide(color: AppColorConst.hideBgColor),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 5,
                                  ),
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    color: AppColorConst.primaryColor,
                                    size: 24,
                                  ),
                                ],
                              ),
                              leading: IconButton(
                                  onPressed: () {
                                    value.isFavoriteApi(
                                        granthaId: widget.granthaId, isQuery: true, mainIndexId: widget.mainIndexId.toString(), subIndexId: subIndexData?.id.toString() ?? "0", context: context);
                                  },
                                  icon: Icon(
                                    subIndexData?.isFavourite == 1 ? Icons.bookmark : Icons.bookmark_border,
                                    color: AppColorConst.primaryColor,
                                  )),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChangeNotifierProvider(
                                      create: (_) => SearchHomeAllGranthaViewModel(
                                        nextBtn: subIndex,
                                        title: widget.title ?? "",
                                        mainIndexData: value.fetchGranthaData.data?[widget.mainIndex].mainIndex ?? [],
                                        // mainIndexData: widget.mainIndexSearch,
                                        // subIndexData: widget.subIndexSearch,
                                        subIndexData: value.fetchGranthaData.data?[widget.mainIndex].mainIndex?[widget.index].subIndexData ?? [],
                                        previousIndex: widget.index - 1,
                                        nextIndex: widget.index,
                                        currentSubIndexId: subIndexData?.id ?? 0,
                                        context: context,
                                      ),
                                      child: SearchGranthDetailsPage(),
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    );
                  case Status.error:
                    return Center(
                      child: Text(value.fetchGranthaData.message.toString()),
                    );
                  default:
                    return SizedBox.shrink();
                }
              },
            ),
            if (provider.showHiddenSwitch) ...[
              Consumer<GranthaViewModel>(builder: (context, value, child) {
                switch (value.hideData.status) {
                  case Status.loading:
                    return Center(
                        child: CircularProgressIndicator(
                      color: AppColorConst.primaryColor,
                    ));
                  case Status.completed:
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: provider.hideData.data?.length ?? 0,
                        itemBuilder: (context, subIndex) {
                          final subIndexData = provider.hideData.data?[subIndex];
                          return Card(
                            child: ListTile(
                              contentPadding: EdgeInsets.symmetric(horizontal: 8.0),
                              dense: true,
                              title: Text(
                                subIndexData?.name ?? "",
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColorConst.primaryColor.withOpacity(0.2)),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                    splashColor: Colors.transparent,
                                    highlightColor: Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () {
                                      provider.toggleVisibilityApi(subIndexID: subIndexData?.id ?? 0, isFetchGranthaData: true, mainIndexID: widget.mainIndexId, granthaId: widget.granthaId);
                                    },
                                    child: Chip(
                                      label: Text("Unhide", style: TextStyle(color: AppColorConst.unHideFgColor)),
                                      backgroundColor: AppColorConst.unHideBgColor,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: AppColorConst.unHideBgColor)),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 5,
                                  ),
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    color: AppColorConst.primaryColor.withOpacity(0.2),
                                    size: 24,
                                  ),
                                ],
                              ),
                              leading: IconButton(
                                  onPressed: () async {
                                    // value.isFavoriteApi(granthaId: widget.granthaId, isQuery: true, mainIndexId: widget.mainIndexId.toString(), subIndexId: subIndexData?.id.toString() ?? "0", context: context);
                                  },
                                  icon: Icon(
                                    subIndexData?.isFavourite == 1 ? Icons.bookmark : Icons.bookmark_border,
                                    color: AppColorConst.primaryColor.withOpacity(0.2),
                                  )),
                              onTap: () {
                                // Navigator.push(
                                //   context,
                                //   MaterialPageRoute(
                                //     builder: (_) => ChangeNotifierProvider(
                                //       create: (_) => SearchHomeAllGranthaViewModel(
                                //         nextBtn: subIndex,
                                //         title: subIndexData?.name ?? "",
                                //         mainIndexData: value.fetchGranthaData.data?[widget.mainIndex].mainIndex ?? [],
                                //         subIndexData: (provider.hideData.data ?? [])
                                //             .map((e) => SubIndex(
                                //           id: e.id,
                                //           mainIndexId: e.mainIndexId,
                                //           name: e.name,
                                //           tags: e.tags,
                                //           status: e.status,
                                //           isdelete: e.isdelete,
                                //           createdBy: e.createdBy,
                                //           createdAt: e.createdAt,
                                //           updatedAt: e.updatedAt,
                                //           isFavourite: e.isFavourite,
                                //         )).toList(),
                                //
                                //
                                //         previousIndex: widget.index - 1,
                                //         nextIndex: widget.index,
                                //         currentSubIndexId: subIndexData?.id ?? 0,
                                //         context: context,
                                //       ),
                                //       child: SearchGranthDetailsPage(),
                                //     ),
                                //   ),
                                // );
                              },
                            ),
                          );
                        },
                      ),
                    );
                  case Status.error:
                    return Center(
                      child: Text(value.hideData.message.toString()),
                    );
                  default:
                    return SizedBox.shrink();
                }
              }),
            ],
          ],
        ),
      ),
    );
  }
}

class BaseIndex {
  int? id;
  int? mainIndexId;
  String? name;
  int? isFavourite;
}
