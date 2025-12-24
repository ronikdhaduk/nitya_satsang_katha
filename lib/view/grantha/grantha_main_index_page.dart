import 'dart:convert';
import 'dart:developer';

import 'package:animated_search/animated_search.dart';
import 'package:nitya_satsang_katha/models/all_grantha/all_fetch_grantha_data_model.dart' as allFetch;
import 'package:nitya_satsang_katha/utils/enums.dart';
import 'package:nitya_satsang_katha/utils/local_data.dart';
import 'package:nitya_satsang_katha/utils/utils.dart';
import 'package:nitya_satsang_katha/view/grantha/grantha_sub_index_page.dart';
import 'package:nitya_satsang_katha/view_model/grantha_view_model/grantha_view_model.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';

import '../../utils/app_color_const.dart';
import '../../view_model/grantha_view_model/grantha_details_page_view_model.dart';
import 'grantha_details_page.dart';

class GranthaMainIndexPage extends StatefulWidget {
  final String id, title, search;

  GranthaMainIndexPage({super.key, required this.id, required this.title, this.search = ""});

  @override
  State<GranthaMainIndexPage> createState() => _GranthaMainIndexPageState();
}

class _GranthaMainIndexPageState extends State<GranthaMainIndexPage> {
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      Provider.of<GranthaViewModel>(context, listen: false).mainIndexApi(id: widget.id, search: widget.search);

      final data = await StorageHelper.getLastPageData();
      if (data == null) return;
      Utils.showCustomAlertDialog(
        context: context,
        yesPressed: () async {
          Navigator.pop(context);

          // Decode Data
          // List<MainIndexModelClassData> mainList = [];
          // List<SubIndex> subList = [];
          List<allFetch.MainIndex> mainList = [];
          List<allFetch.SubIndex> subList = [];

          if (data["mainIndexData"] != null) {
            List decodedMain = jsonDecode(data["mainIndexData"]);
            mainList = decodedMain.map((e) => allFetch.MainIndex.fromJson(e)).toList();
          }

          if (data["subIndexData"] != null) {
            List decodedSub = jsonDecode(data["subIndexData"]);
            subList = decodedSub.map((e) => allFetch.SubIndex.fromJson(e)).toList();
          }

          // Navigate
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider(
                create: (_) => GranthaDetailsPageViewModel(
                  nextBtn: data["nextBtn"],
                  title: data["title"],
                  mainIndexData: mainList,
                  subIndexData: subList,
                  previousIndex: data["previousIndex"],
                  nextIndex: data["nextIndex"],
                  currentSubIndexId: data["currentSubIndexId"],
                  context: context,
                ),
                child: GranthaDetailsPage(),
              ),
            ),
          );
        },
      );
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
          if (provider.mainIndexData.data?.isNotEmpty ?? false) ...[
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Consumer<GranthaViewModel>(
                builder: (context, viewModel, _) => IconButton(
                  onPressed: () {
                    viewModel.isShowSearchGranthaMainIndexPageFun();
                    if (!viewModel.isShowSearchGranthaMainIndex) {
                      searchController.clear();
                      provider.mainIndexApi(id: widget.id, search: "");
                    }
                  },
                  icon: Icon(viewModel.isShowSearchGranthaMainIndex ? Icons.close : Icons.search),
                ),
              ),
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          Visibility(
              visible: provider.isShowSearchGranthaMainIndex,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: searchController,
                  cursorColor: AppColorConst.primaryColor,
                  onChanged: (query) {
                    provider.mainIndexApi(search: searchController.text, id: widget.id);
                  },
                  decoration: InputDecoration(
                    hintText: "Search",
                    filled: true,
                    fillColor: Color.fromARGB(1, 255, 255, 255),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 0.0.h, horizontal: 0.0.w),
                    // Decrease vertical padding to reduce height
                    prefixIcon: Icon(
                      Icons.search,
                      color: AppColorConst.primaryColor,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(3.w),
                      borderSide: BorderSide(color: AppColorConst.primaryColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(3.w),
                      borderSide: BorderSide(color: AppColorConst.primaryColor),
                    ),
                  ),
                ),
              )),
          Consumer<GranthaViewModel>(builder: (context, value, child) {
            switch (value.mainIndexData.status) {
              case Status.loading:
                return Center(
                    child: CircularProgressIndicator(
                  color: AppColorConst.primaryColor,
                ));
              case Status.completed:
                if (value.mainIndexData.data?.isEmpty ?? false) {
                  return Expanded(
                    child: Center(child: Text("Data not found!")),
                  );
                }
                return Expanded(
                  child: ListView.builder(
                    itemCount: value.mainIndexData.data?.length ?? 0,
                    padding: EdgeInsets.all(15),
                    itemBuilder: (context, index) {
                      final dataIndex = value.mainIndexData.data![index];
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
                          trailing: Icon(
                            Icons.arrow_forward,
                            color: AppColorConst.primaryColor,
                          ),
                          onTap: () async {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => GranthaSubIndexPage(granthaID: widget.id, mainIndexId: dataIndex.id ?? 0, title: dataIndex.name ?? "", index: index),
                                ));
                          },
                        ),
                      );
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
          }),
        ],
      ),
    );
  }
}
