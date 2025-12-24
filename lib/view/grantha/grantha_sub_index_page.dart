import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:nitya_satsang_katha/utils/enums.dart';
import 'package:nitya_satsang_katha/utils/utils.dart';
import 'package:provider/provider.dart';
import '../../utils/app_color_const.dart';
import '../../utils/local_data.dart';
import '../../view_model/grantha_view_model/grantha_details_page_view_model.dart';
import '../../view_model/grantha_view_model/grantha_view_model.dart';
import 'grantha_details_page.dart';

class GranthaSubIndexPage extends StatefulWidget {
  final String title;
  final String granthaID;
  final int index;
  final int mainIndexId;

  const GranthaSubIndexPage({super.key, required this.mainIndexId, required this.title, required this.index, required this.granthaID});

  @override
  State<GranthaSubIndexPage> createState() => _GranthaSubIndexPageState();
}

class _GranthaSubIndexPageState extends State<GranthaSubIndexPage> with RouteAware {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<GranthaViewModel>(context, listen: false);
      provider.hideDataApi(mainIndexID: widget.mainIndexId);
      // provider.setInitialList(provider.mainIndexData.data?[widget.index].subIndex ?? [], "${provider.mainIndexData.data?[widget.index].id}");
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<GranthaViewModel>(context);
    log("message ${provider.hideData.data}");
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
          children: [
            Consumer<GranthaViewModel>(
              builder: (context, value, child) {
                switch (value.mainIndexData.status) {
                  case Status.loading:
                    return Center(
                        child: CircularProgressIndicator(
                      color: AppColorConst.primaryColor,
                    ));
                  case Status.completed:
                    if (value.mainIndexData.data?.isEmpty ?? false) {
                      return Center(child: Text("Data not found!"));
                    }
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: value.mainIndexData.data?[widget.index].subIndexData?.length ?? 0,
                        itemBuilder: (context, subIndex) {
                          final subIndexData = value.mainIndexData.data?[widget.index].subIndexData?[subIndex];
                          return provider.showHiddenSwitch || subIndexData?.status == 1
                              ? Card(
                                  child: ListTile(
                                    contentPadding: EdgeInsets.symmetric(horizontal: 8.0),
                                    dense: true,
                                    title: Text(
                                      subIndexData?.name ?? "",
                                      style: TextStyle(
                                          fontSize: 15, fontWeight: FontWeight.bold, color: subIndexData?.status == 1 ? AppColorConst.primaryColor : AppColorConst.primaryColor.withOpacity(0.5)),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        InkWell(
                                          splashColor: Colors.transparent,
                                          highlightColor: Colors.transparent,
                                          borderRadius: BorderRadius.circular(8),
                                          onTap: () {
                                            // hide data and remove data this list and add data in hide list
                                            log("hide:=>  ${provider.mainIndexData.data?[widget.index].id}");
                                            provider.toggleVisibilityApi(subIndexID: subIndexData?.id ?? 0, mainIndexID: widget.mainIndexId, granthaId: widget.granthaID);
                                            // provider.hideItem(subIndexData, subIndex, provider.mainIndexData.data?[widget.index].id.toString() ?? "");
                                          },
                                          child: subIndexData?.status == 1
                                              ? Chip(
                                                  label: Text(
                                                    'Hide',
                                                    style: TextStyle(color: AppColorConst.primaryColor),
                                                  ),
                                                  backgroundColor: AppColorConst.hideBgColor,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.all(Radius.circular(8)),
                                                    side: BorderSide(color: AppColorConst.hideBgColor),
                                                  ),
                                                )
                                              : Chip(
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
                                          color: subIndexData?.status == 1 ? AppColorConst.primaryColor : AppColorConst.primaryColor.withOpacity(0.5),
                                          size: 24,
                                        ),
                                      ],
                                    ),
                                    leading: IconButton(
                                        onPressed: () {
                                          if (subIndexData?.status == 1) {
                                            value.isFavoriteApi(granthaId: widget.granthaID, mainIndexId: widget.mainIndexId.toString(), subIndexId: subIndexData?.id.toString() ?? "", context: context);
                                          }
                                        },
                                        icon: Icon(
                                          subIndexData?.isFavourite == 1 ? Icons.bookmark : Icons.bookmark_border,
                                          color: subIndexData?.status == 1 ? AppColorConst.primaryColor : AppColorConst.primaryColor.withOpacity(0.5),
                                        )),
                                    onTap: () async {
                                      if (subIndexData?.status == 1) {
                                        // Save data in local storage
                                        await StorageHelper.saveLastPageData(
                                          nextBtn: subIndex,
                                          title: subIndexData?.name ?? "",
                                          mainIndexData: value.mainIndexData.data?.map((e) => e.toJson()).toList() ?? [],
                                          subIndexData: value.mainIndexData.data?[widget.index].subIndexData?.map((e) => e.toJson()).toList() ?? [],
                                          previousIndex: widget.index - 1,
                                          nextIndex: widget.index,
                                          currentSubIndexId: subIndexData?.id ?? 0,
                                        );
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => ChangeNotifierProvider(
                                              create: (_) => GranthaDetailsPageViewModel(
                                                nextBtn: subIndex,
                                                title: widget.title ?? "",
                                                mainIndexData: value.mainIndexData.data ?? [],
                                                subIndexData: value.mainIndexData.data?[widget.index].subIndexData ?? [],
                                                previousIndex: widget.index - 1,
                                                nextIndex: widget.index,
                                                currentSubIndexId: subIndexData?.id ?? 0,
                                                context: context,
                                              ),
                                              child: GranthaDetailsPage(),
                                            ),
                                          ),
                                        ).then((value) {
                                          provider.mainIndexApi(id: widget.granthaID, search: "");
                                        });
                                      }
                                    },
                                  ),
                                )
                              : SizedBox.shrink();
                        },
                      ),
                    );
                  case Status.error:
                    return Center(
                      child: Text(value.mainIndexData.message.toString()),
                    );
                  default:
                    return SizedBox.shrink();
                }
              },
            ),
            // if (provider.showHiddenSwitch) ...[
            //   Consumer<GranthaViewModel>(
            //     builder: (context, value, child) {
            //       switch (value.hideData.status) {
            //         case Status.loading:
            //           return Center(
            //               child: CircularProgressIndicator(
            //             color: AppColorConst.primaryColor,
            //           ));
            //         case Status.completed:
            //           return ListView.builder(
            //             shrinkWrap: true,
            //             physics: NeverScrollableScrollPhysics(),
            //             itemCount: provider.hideData.data?.length ?? 0,
            //             itemBuilder: (context, subIndex) {
            //               final hiddenData = provider.hideData.data?[subIndex];
            //               return Card(
            //                 child: ListTile(
            //                   contentPadding: EdgeInsets.symmetric(horizontal: 8.0),
            //                   dense: true,
            //                   leading: IconButton(
            //                       onPressed: () {
            //                         // value.isFavoriteApi(granthaId: widget.granthaID, mainIndexId: widget.mainIndexId.toString(), subIndexId: hiddenData?.id.toString() ?? "", context: context);
            //                       },
            //                       icon: Icon(
            //                         hiddenData?.isFavourite == 1 ? Icons.bookmark : Icons.bookmark_border,
            //                         color: AppColorConst.primaryColor.withOpacity(0.2),
            //                       )),
            //                   title: Text(
            //                     hiddenData?.name ?? "",
            //                     style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColorConst.primaryColor.withOpacity(0.2)),
            //                   ),
            //                   trailing: Row(
            //                     mainAxisSize: MainAxisSize.min,
            //                     children: [
            //                       InkWell(
            //                         splashColor: Colors.transparent,
            //                         highlightColor: Colors.transparent,
            //                         borderRadius: BorderRadius.circular(8),
            //                         onTap: () {
            //                           log("hiddenData:=>  ${provider.mainIndexData.data?[widget.index].id}");
            //                           provider.toggleVisibilityApi(subIndexID: hiddenData?.id ?? 0, mainIndexID: widget.mainIndexId, granthaId: widget.granthaID);
            //                         },
            //                         child: Chip(
            //                           label: Text("Unhide", style: TextStyle(color: AppColorConst.unHideFgColor)),
            //                           backgroundColor: AppColorConst.unHideBgColor,
            //                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: AppColorConst.unHideBgColor)),
            //                         ),
            //                       ),
            //                       Icon(
            //                         Icons.arrow_forward_ios,
            //                         color: AppColorConst.primaryColor.withOpacity(0.2),
            //                         size: 24,
            //                       ),
            //                     ],
            //                   ),
            //                   onTap: () {
            //                     // Navigator.push(
            //                     //   context,
            //                     //   MaterialPageRoute(
            //                     //     builder: (_) => ChangeNotifierProvider(
            //                     //       create: (_) => GranthaDetailsPageViewModel(
            //                     //         nextBtn: subIndex,
            //                     //         title: hiddenData?.name ?? "",
            //                     //         mainIndexData: value.mainIndexData.data ?? [],
            //                     //         subIndexData: (provider.hideData.data ?? [])
            //                     //             .map((e) => SubIndex(
            //                     //                   id: e.id,
            //                     //                   mainIndexId: e.mainIndexId,
            //                     //                   name: e.name,
            //                     //                   tags: e.tags,
            //                     //                   status: e.status,
            //                     //                   isdelete: e.isdelete,
            //                     //                   createdBy: e.createdBy,
            //                     //                   createdAt: e.createdAt,
            //                     //                   updatedAt: e.updatedAt,
            //                     //                   isFavourite: e.isFavourite,
            //                     //                 ))
            //                     //             .toList(),
            //                     //         previousIndex: widget.index - 1,
            //                     //         nextIndex: widget.index,
            //                     //         currentSubIndexId: hiddenData?.id ?? 0,
            //                     //         context: context,
            //                     //       ),
            //                     //       child: GranthaDetailsPage(),
            //                     //     ),
            //                     //   ),
            //                     // );
            //                   },
            //                 ),
            //               );
            //             },
            //           );
            //         case Status.error:
            //           return Center(
            //             child: Text(value.hideData.message.toString()),
            //           );
            //         default:
            //           return SizedBox.shrink();
            //       }
            //     },
            //   ),
            // ],
          ],
        ),
      ),
    );
  }
}
