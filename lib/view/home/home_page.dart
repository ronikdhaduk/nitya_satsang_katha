import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nitya_satsang_katha/utils/app_color_const.dart';
import 'package:nitya_satsang_katha/view/search_home_all_granth/search_main_index_listing_page.dart';
import 'package:nitya_satsang_katha/view_model/grantha_view_model/local_grantha_service.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';

import '../../component/html_highlighter_provider.dart';
import '../../data/network/network_api_services.dart';
import '../../utils/enums.dart';
import '../../utils/local_data.dart';
import '../../view_model/book_view_model/local_book_service.dart';
import '../../view_model/grantha_view_model/grantha_view_model.dart';
import '../book/categories_books_page.dart';
import '../favorite/is_favorite_list_page.dart';
import '../grantha/grantha_page.dart';
import '../login/login_page.dart';

class HomePage extends StatefulWidget {
  HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final String userName = NetworkApiServices().localStorage.read("userName") ?? "";

  final List<Map<String, dynamic>> titleImageList = [
    {
      "image": "assets/images/katha_collection.jpg",
    },
    {
      "image": "assets/images/granth_collection.jpg",
    },
  ];

  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    Future.delayed(Duration.zero, () {
      if (!mounted) return;
      try {
        final model = Provider.of<GranthaViewModel>(context, listen: false);
        model.allFetchGranthaDataApi();
      } catch (e) {
        debugPrint("Provider error: $e");
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    // final size = MediaQuery.of(context).size;
    final provider = Provider.of<GranthaViewModel>(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColorConst.primaryColor,
        foregroundColor: Colors.white,
        title: Text(
          "Satsang Katha SGVP",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => IsFavoriteListPage()));
              },
              icon: Icon(Icons.bookmark)),
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Consumer<GranthaViewModel>(
              builder: (context, viewModel, _) => IconButton(
                onPressed: () {
                  viewModel.isShowSearchGranthaFunHomePage();
                  if (!viewModel.isShowSearchGranthaHome) {
                    provider.searchController.clear();
                  }
                },
                icon: Icon(viewModel.isShowSearchGranthaHome ? Icons.close : Icons.search),
              ),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: AppColorConst.primaryColor.withOpacity(0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColorConst.primaryColor,
                    child: Text(
                      userName.isNotEmpty ? userName[0].toUpperCase() : "",
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(userName, style: TextStyle(color: Colors.white, fontSize: 18)),
                  Text("${NetworkApiServices().localStorage.read("email") ?? ""}", style: TextStyle(color: Colors.white, fontSize: 14)),
                ],
              ),
            ),
            ListTile(
              leading: Icon(Icons.bookmark, color: Colors.black),
              title: Text(
                'Favorite',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
              ),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => IsFavoriteListPage()));
              },
            ),
            ListTile(
              leading: Icon(Icons.logout, color: Colors.black),
              title: Text(
                'Logout',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
              ),
              onTap: () {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) {
                    return AlertDialog(
                      backgroundColor: Colors.white,
                      title: const Text(
                        "Logout Confirmation",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      content: const Text("Are you sure you want to log out?"),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text("No", style: TextStyle(color: AppColorConst.primaryColor)),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColorConst.primaryColor,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: ()async{
                            final provider = context.read<HtmlHighlighterProvider>();
                            provider.cleanAllHighLightAndOther();
                            await StorageHelper.clearLastPageData();
                            await LocalGranthaService().clearAllData();
                            await LocalBookService().clearAllData();
                            await NetworkApiServices().localStorage.erase();
                            Navigator.pop(context);
                            await Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage()));
                          },
                          child: const Text("Logout"),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Center(
            child: Column(
              children: [
                Visibility(
                    visible: provider.isShowSearchGranthaHome,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          TextFormField(
                            controller: provider.searchController,
                            cursorColor: AppColorConst.primaryColor,
                            onChanged: (query) {
                              // Debounce (stop typing)
                              if (_debounce?.isActive ?? false) _debounce!.cancel();
                              _debounce = Timer(Duration(seconds: 1), () {
                                provider.fetchGranthaDataApi(data: {"search": provider.searchController.text});
                              });
                            },
                            decoration: InputDecoration(
                              hintText: "Search Granth",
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
                          if (!provider.isSearchStartedHome) ...[
                            SizedBox.shrink()
                          ] else ...[
                            Consumer<GranthaViewModel>(
                              builder: (context, value, child) {
                                switch (value.fetchGranthaData.status) {
                                  case Status.loading:
                                    return const Center(
                                      child: CircularProgressIndicator(color: AppColorConst.primaryColor),
                                    );

                                  case Status.completed:
                                    final fetchGranthDataList = value.fetchGranthaData.data ?? [];
                                    if (fetchGranthDataList.isEmpty) {
                                      return Center(child: Text("Data not found!"));
                                    }
                                    return ListView.builder(
                                      shrinkWrap: true,
                                      physics: NeverScrollableScrollPhysics(),
                                      padding: const EdgeInsets.symmetric(vertical: 5),
                                      itemCount: fetchGranthDataList.length,
                                      itemBuilder: (context, index) {
                                        final data = fetchGranthDataList[index];

                                        return Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(10),
                                            onTap: () {
                                              Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                      builder: (context) => SearchMainIndexListingPage(
                                                            granthaID: data.id.toString(),
                                                            title: data.title ?? "",
                                                            mainIndex: index,
                                                            mainIndexSearch: data.mainIndex ?? [],
                                                          )));
                                            },
                                            child: Card(
                                              elevation: 3,
                                              color: Color(0xFFffefd6),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              clipBehavior: Clip.antiAlias,
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Container(
                                                    width: double.infinity,
                                                    color: AppColorConst.primaryColor,
                                                    padding: const EdgeInsets.symmetric(
                                                      vertical: 8,
                                                      horizontal: 6,
                                                    ),
                                                    child: Text(
                                                      data.title ?? "",
                                                      textAlign: TextAlign.start,
                                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                                                      overflow: TextOverflow.ellipsis,
                                                      maxLines: 2,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    );

                                  case Status.error:
                                    return Center(
                                      child: Text(value.fetchGranthaData.message.toString()),
                                    );

                                  default:
                                    return const SizedBox.shrink();
                                }
                              },
                            ),
                          ],
                        ],
                      ),
                    )),
                Consumer<GranthaViewModel>(builder: (context, value, child) {
                  switch(value.allFetchGranthaData.status) {
                    case Status.loading:
                      return Center(child: CircularProgressIndicator(color: AppColorConst.primaryColor,),);
                    case Status.completed:
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: titleImageList.length,
                        itemBuilder: (context, index) {
                          final item = titleImageList[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {
                                  if (index == 0) {
                                    Navigator.push(context, MaterialPageRoute(builder: (context) => GranthaPage()));
                                  } else if (index == 1) {
                                    Navigator.push(context, MaterialPageRoute(builder: (context) => CategoriesBooksPage()));
                                  }
                                },
                                child: Container(
                                    margin: EdgeInsets.all(8),
                                    padding: EdgeInsets.all(8),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.asset(
                                        item['image'] ?? "",
                                        fit: BoxFit.contain,
                                      ),
                                    )),
                              ),
                            ],
                          );
                        },
                      );
                    case Status.error:
                      return Center(child: Text(value.allFetchGranthaData.message.toString()),);
                    default:
                      return SizedBox.shrink();
                  }
                },),
                
              ],
            ),
          ),
        ),
      ),
    );
  }
}
