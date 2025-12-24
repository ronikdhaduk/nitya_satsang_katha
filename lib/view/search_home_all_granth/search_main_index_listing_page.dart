import 'package:flutter/material.dart';
// import 'package:nitya_satsang_katha/models/grantha_models/fetch_grantha_data_model_class.dart';
import 'package:nitya_satsang_katha/view/search_home_all_granth/search_sub_index_listing_page.dart';
import 'package:provider/provider.dart';

import '../../models/all_grantha/all_fetch_grantha_data_model.dart';
import '../../utils/app_color_const.dart';
import '../../view_model/grantha_view_model/grantha_view_model.dart';
class SearchMainIndexListingPage extends StatefulWidget {
  final String title;
  final String granthaID;
  final int mainIndex;
  final List<MainIndex> mainIndexSearch;
  const SearchMainIndexListingPage({super.key, required this.title, required this.mainIndex, required this.mainIndexSearch, required this.granthaID});

  @override
  State<SearchMainIndexListingPage> createState() => _SearchMainIndexListingPageState();
}

class _SearchMainIndexListingPageState extends State<SearchMainIndexListingPage> {
  //
  // @override
  // void initState() {
  //   super.initState();
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     Provider.of<GranthaViewModel>(context, listen: false)
  //         .mainIndexApi(id: widget.granthaID, search: "");
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColorConst.primaryColor,
        foregroundColor: Colors.white,
        title: Text(widget.title, style: TextStyle(fontWeight: FontWeight.bold),),
      ),
      body: Column(
        children: [
          Consumer<GranthaViewModel>(builder: (context, value, child) {
            return Expanded(
              child: widget.mainIndexSearch.isEmpty ? Center(child: Text("Data not found!")) : ListView.builder(
                itemCount: widget.mainIndexSearch.length ?? 0,
                padding: EdgeInsets.all(15),
                itemBuilder: (context, index) {
                  final dataIndex = widget.mainIndexSearch[index];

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
                        Navigator.push(context, MaterialPageRoute(builder: (context) =>
                            SearchSubIndexListingPage(granthaId:widget.granthaID, mainIndexId: dataIndex.id ?? 0, title: dataIndex.name ?? "",mainIndex: widget.mainIndex, index: index, subIndexSearch: dataIndex.subIndexData ?? [], mainIndexSearch: widget.mainIndexSearch,),
                        ));
                      },
                    ),
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}
