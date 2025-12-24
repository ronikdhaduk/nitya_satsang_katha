import 'package:flutter/material.dart';
import 'package:nitya_satsang_katha/utils/app_color_const.dart';
import 'package:nitya_satsang_katha/utils/enums.dart';
import 'package:nitya_satsang_katha/view/favorite/is_favorite_details_page.dart';
import 'package:nitya_satsang_katha/view_model/favorite_view_model/is_favorite_list_details_page_view_model.dart';
import 'package:provider/provider.dart';

import '../../view_model/favorite_view_model/is_favorite_list_view_model.dart';

class FavoriteSubIndexListPage extends StatefulWidget {
  final String title;
  final int index;
  const FavoriteSubIndexListPage({super.key, required this.index, required this.title});

  @override
  State<FavoriteSubIndexListPage> createState() => _FavoriteSubIndexListPageState();
}

class _FavoriteSubIndexListPageState extends State<FavoriteSubIndexListPage> {
  @override
  Widget build(BuildContext context) {
    // final provider = Provider.of<IsFavoriteListViewModel>(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColorConst.primaryColor,
        foregroundColor: Colors.white,
        title: Text(
          widget.title,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<IsFavoriteListViewModel>(
        builder: (context, value, child) {
          switch (value.isFavoriteMainIndex.status) {
            case Status.loading:
              return Center(child: CircularProgressIndicator(color: AppColorConst.primaryColor,));
            case Status.completed:
              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: value.isFavoriteMainIndex.data?[widget.index].subIndex?.length ?? 0,
                      padding: EdgeInsets.all(15),
                      itemBuilder: (context, subIndex) {
                        final subIndexData = value.isFavoriteMainIndex.data?[widget.index].subIndex?[subIndex];
                        return Card(
                          child: ListTile(
                              contentPadding: EdgeInsets.symmetric(horizontal: 8.0),
                              dense: true,
                              title: Text(subIndexData?.name ?? "", style: TextStyle(fontSize: 15, color: AppColorConst.primaryColor, fontWeight: FontWeight.bold),),
                              leading: IconButton(onPressed: () {
                                value.isFavoriteApi(mainIndexId: value.isFavoriteMainIndex.data?[widget.index].id.toString() ?? "", subIndexId: subIndexData?.id.toString() ?? "", context: context);
                              }, icon: Icon(Icons.bookmark, color: AppColorConst.primaryColor,)),
                              trailing: Icon(Icons.arrow_forward, color: AppColorConst.primaryColor,),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChangeNotifierProvider(
                                      create: (_) => IsFavoriteListDetailsPageViewModel(
                                        nextBtn: subIndex,
                                        title: widget.title,
                                        mainIndexData: value.isFavoriteMainIndex.data ?? [],
                                        subIndexData: value.isFavoriteMainIndex.data?[widget.index].subIndex ?? [],
                                        previousIndex: widget.index - 1,
                                        nextIndex: widget.index,
                                        currentSubIndexId: subIndexData?.id ?? 0,
                                        context: context,
                                      ),
                                      child: IsFavoriteDetailsPage(),
                                    ),
                                  ),
                                );
                              }
                          ),
                        );

                      },
                    ),
                  ),
                ],
              );
            case Status.error:
              return Center(
                child: Text(value.isFavoriteMainIndex.message.toString()),
              );
            default:
              return SizedBox.shrink();
          }
        },
      ),
    );
  }
}
