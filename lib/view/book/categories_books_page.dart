import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:nitya_satsang_katha/view/book/recursion_categories_list_page.dart';
import 'package:provider/provider.dart';

import '../../utils/app_color_const.dart';
import '../../utils/enums.dart';
import '../../utils/utils.dart';
import '../../view_model/book_view_model/book_view_model.dart';
import 'recursion_book_list_page.dart';

class CategoriesBooksPage extends StatefulWidget {
  const CategoriesBooksPage({super.key});

  @override
  State<CategoriesBooksPage> createState() => _CategoriesBooksPageState();
}

class _CategoriesBooksPageState extends State<CategoriesBooksPage> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<BookViewModel>(context, listen: false).categoriesWithBooksApi(context: context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColorConst.primaryColor,
        foregroundColor: Colors.white,
        title: Text(
          "Categories With Books",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<BookViewModel>(
        builder: (context, value, child) {
          switch (value.categoriesWithBooksData.status) {
            case Status.loading:
              return Center(
                  child: CircularProgressIndicator(
                color: AppColorConst.primaryColor,
              ));
            case Status.completed:
              final categoriesWithBooksList = value.categoriesWithBooksData.data;
              if (categoriesWithBooksList?.isEmpty ?? false) {
                return Center(child: Text("Data not found!"));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(15),
                itemCount: categoriesWithBooksList?.length,
                itemBuilder: (context, index) {
                  final data = categoriesWithBooksList?[index];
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
                      title: Text(data?.name ?? "", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColorConst.primaryColor)),
                      trailing: Icon(
                        Icons.arrow_forward,
                        color: AppColorConst.primaryColor,
                      ),
                      onTap: () {
                        log("name: ${data?.name ?? ""}, pdf: ${data?.pdf}");
                        if ((data?.books.isEmpty ?? false) && (data?.children.isEmpty ?? false)) {
                          Utils.showToastErrorMessage("Books and Categories not found! ", context);
                        } else if(data?.books.isNotEmpty ?? false){
                          Navigator.push(context, MaterialPageRoute(builder: (context) => RecursionBookListPage(booksList: data!.books,)));
                        }else{
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RecursionCategoriesListPage(childrenList: data?.children ?? [], appBarTitle: data?.name ?? "",),),);
                        }
                      },
                    ),
                  );
                },
              );
            case Status.error:
              return Center(
                child: Text(value.categoriesWithBooksData.message.toString()),
              );
            default:
              return SizedBox.shrink();
          }
        },
      ),
    );
  }
}
