import 'package:flutter/material.dart';
import 'package:nitya_satsang_katha/main.dart';
import 'package:nitya_satsang_katha/utils/enums.dart';
import 'package:nitya_satsang_katha/view/favorite/favorite_sub_index_list_page.dart';
import 'package:nitya_satsang_katha/view_model/favorite_view_model/is_favorite_list_view_model.dart';
import 'package:provider/provider.dart';

import '../../utils/app_color_const.dart';

class IsFavoriteListPage extends StatefulWidget {
  const IsFavoriteListPage({super.key});

  @override
  State<IsFavoriteListPage> createState() => _IsFavoriteListPageState();
}

class _IsFavoriteListPageState extends State<IsFavoriteListPage> with RouteAware   {

  Future<void> _loadData() async {
    Future.delayed(Duration.zero, () {
      if (!mounted) return;
      try {
        final model = Provider.of<IsFavoriteListViewModel>(context, listen: false);
        model.isFavoriteListMainIndexApi(context);
      } catch (e) {
        debugPrint("Provider error: $e");
      }
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _loadData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }
  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    // final provider = Provider.of<IsFavoriteListViewModel>(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColorConst.primaryColor,
        foregroundColor: Colors.white,
        title: Text("Favorite", style: TextStyle(fontWeight: FontWeight.bold),),
      ),
      body: Consumer<IsFavoriteListViewModel>(builder: (context, value, child) {
        switch(value.isFavoriteMainIndex.status) {

          case Status.loading:
            return Center(child: CircularProgressIndicator(color: AppColorConst.primaryColor,));
          case Status.completed:
            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: value.isFavoriteMainIndex.data?.length ?? 0,
                    padding: EdgeInsets.all(15),
                    itemBuilder: (context, index) {
                      final dataIndex = value.isFavoriteMainIndex.data![index];
                      return Card(
                        margin: EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(horizontal: 8.0),
                          leading: CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColorConst.primaryColor,
                            child: Text(
                              "${index + 1}",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(dataIndex.name ?? "", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColorConst.primaryColor)),
                          trailing: Icon(Icons.arrow_forward, color: AppColorConst.primaryColor,),
                          onTap: (){
                            Navigator.push(context, MaterialPageRoute(builder: (context) => FavoriteSubIndexListPage(title: dataIndex.name ?? "",index: index,)));
                          },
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
      },),
    );
  }
}

// Column(
//   children: List.generate(
//     value.isFavoriteMainIndex.data?[index].subIndex?.length ?? 0,
//         (subIndex) {
//       final subIndexData = value.isFavoriteMainIndex.data?[index].subIndex?[subIndex];
//       return ListTile(
//         contentPadding: EdgeInsets.symmetric(horizontal: 8.0),
//         dense: true,
//         title: Text(subIndexData?.name ?? "", style: TextStyle(fontSize: 15, color: AppColorConst.primaryColor, fontWeight: FontWeight.bold),),
//         trailing: IconButton(onPressed: () {
//           value.isFavoriteApi(mainIndexId: value.isFavoriteMainIndex.data?[index].id.toString() ?? "", subIndexId: subIndexData?.id.toString() ?? "", context: context);
//         }, icon: Icon(Icons.bookmark, color: AppColorConst.primaryColor,)),
//         onTap: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) => ChangeNotifierProvider(
//                 create: (_) => IsFavoriteListDetailsPageViewModel(
//                   nextBtn: subIndex,
//                   title: dataIndex.name ?? "",
//                   mainIndexData: value.isFavoriteMainIndex.data ?? [],
//                   subIndexData: value.isFavoriteMainIndex.data?[index].subIndex ?? [],
//                   previousIndex: index - 1,
//                   nextIndex: index,
//                   currentSubIndexId: subIndexData?.id ?? 0,
//                   context: context,
//                 ),
//                 child: IsFavoriteDetailsPage(),
//               ),
//             ),
//           );
//         }
//       );
//     },
//   ),
// )