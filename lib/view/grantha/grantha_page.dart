import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nitya_satsang_katha/view/grantha/grantha_main_index_page.dart';
import 'package:provider/provider.dart';

import '../../utils/app_color_const.dart';
import '../../utils/enums.dart';
import '../../view_model/grantha_view_model/grantha_view_model.dart';

class GranthaPage extends StatefulWidget {
  const GranthaPage({super.key});

  @override
  State<GranthaPage> createState() => _GranthaPageState();
}

class _GranthaPageState extends State<GranthaPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GranthaViewModel>(context, listen: false)
          .granthaApi(context: context, search: "");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColorConst.primaryColor,
        foregroundColor: Colors.white,
        title: const Text(
          "Katha",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Consumer<GranthaViewModel>(
            builder: (context, value, child) {
              switch (value.granthaData.status) {
                case Status.loading:
                  return const Center(
                    child: CircularProgressIndicator(color: AppColorConst.primaryColor),
                  );

                case Status.completed:
                  final granthaList = value.granthaData.data ?? [];
                  if(granthaList.isEmpty){
                    return Expanded(child: Center(child: Text("Data not found!")));
                  }
                  return Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(15),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.7,
                      ),
                      itemCount: granthaList.length,
                      itemBuilder: (context, index) {
                        final data = granthaList[index];

                        return InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => GranthaMainIndexPage(id: data.id.toString(), title: data.title ?? "")));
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
                                /// Centered image with fixed height
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.only(topRight: Radius.circular(10), topLeft: Radius.circular(10)),
                                    child: CachedNetworkImage(
                                      imageUrl: data.image ?? "",
                                      fit: BoxFit.cover,
                                      // ensures full image fits
                                      width: double.infinity,
                                      placeholder: (context, url) => const Center(
                                        child: CircularProgressIndicator(
                                          color: Colors.black,
                                        ),
                                      ),
                                      errorWidget: (context, url, error) => const Icon(
                                        Icons.image_not_supported_outlined,
                                        color: Colors.grey,
                                        size: 40,
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  width: double.infinity,
                                  color: AppColorConst.primaryColor,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                    horizontal: 6,
                                  ),
                                  child: Text(
                                    data.title ?? "",
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );

                case Status.error:
                  return Center(
                    child: Text(value.granthaData.message.toString()),
                  );

                default:
                  return const SizedBox.shrink();
              }
            },
          ),
        ],
      ),
    );
  }
}
