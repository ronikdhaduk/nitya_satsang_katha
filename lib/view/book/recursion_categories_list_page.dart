import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nitya_satsang_katha/utils/utils.dart';
import '../../models/book_models/categories_with_books_model.dart';
import '../../utils/app_color_const.dart';
import 'book_description_page.dart';
import 'recursion_book_list_page.dart';

class RecursionCategoriesListPage extends StatelessWidget {
  final List<Category> childrenList;
  final String appBarTitle;

  const RecursionCategoriesListPage({super.key, required this.childrenList, required this.appBarTitle});

  @override
  Widget build(BuildContext context) {
    final imageItems = childrenList.where((b) => (b.image ?? "").trim().isNotEmpty).toList();
    final noImageItems = childrenList.where((b) => (b.image ?? "").trim().isEmpty).toList();

    return Scaffold(
      appBar: AppBar(
          backgroundColor: AppColorConst.primaryColor,
          foregroundColor: Colors.white,
          title: Text(
            appBarTitle,
            style: TextStyle(fontWeight: FontWeight.bold),
          )),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (noImageItems.isNotEmpty) ...[
              ListView.builder(
                itemCount: noImageItems.length,
                padding: const EdgeInsets.all(15),
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  final data = noImageItems[index];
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
                      title: Text(data.name ?? "", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColorConst.primaryColor)),
                      trailing: Icon(
                        Icons.arrow_forward,
                        color: AppColorConst.primaryColor,
                      ),
                      onTap: () {
                        log("recursion categories name: ${data.name}, pdf: ${data.pdf}");
                        if (data.pdf.isNotEmpty) {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => PdfViewBooks(pdfUrl: data.pdf, title: data.name,)));
                        } else {
                          if (data.books.isEmpty && data.children.isEmpty) {
                            Utils.showToastErrorMessage("Books and Categories not found! ", context);
                          } else if (data.books.isEmpty) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RecursionCategoriesListPage(
                                  childrenList: data.children,
                                  appBarTitle: data.name,
                                ),
                              ),
                            );
                          } else {
                            if(data.books.length == 1){
                              log("book ==> ${data.books.length}");
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BookDescriptionPage(
                                      book: Book(id: data.books.first.id, title: data.books.first.title, descriptions: data.books.first.descriptions, image: data.books.first.image, isDelete: data.books.first.isDelete, pdf: data.books.first.pdf),
                                    ),
                                  ));
                            }else{
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RecursionBookListPage(
                                    booksList: data.books,
                                  ),
                                ),
                              );
                            }

                          }
                        }
                      },
                    ),
                  );
                },
              ),
            ],
            if (imageItems.isNotEmpty) ...[
              GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.7,
                ),
                itemCount: imageItems.length,
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                padding: const EdgeInsets.all(15),
                itemBuilder: (context, index) {
                  final data = imageItems[index];
                  return InkWell(
                    onTap: () {
                      log("recursion categories name: ${data.name}, pdf: ${data.pdf}");
                      if (data.pdf.isNotEmpty) {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => PdfViewBooks(pdfUrl: data.pdf, title: data.name,)));
                      } else {
                        if (data.books.isEmpty && data.children.isEmpty) {
                          Utils.showToastErrorMessage("Books and Categories not found! ", context);
                        } else if (data.books.isEmpty) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RecursionCategoriesListPage(
                                childrenList: data.children,
                                appBarTitle: data.name,
                              ),
                            ),
                          );
                        } else {
                          if(data.books.length == 1){
                            log("book ==> ${data.books.length}");
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => BookDescriptionPage(
                                    book: Book(id: data.books.first.id, title: data.books.first.title, descriptions: data.books.first.descriptions, image: data.books.first.image, isDelete: data.books.first.isDelete, pdf: data.books.first.pdf),
                                  ),
                                ));
                          }else{
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RecursionBookListPage(
                                  booksList: data.books,
                                ),
                              ),
                            );
                          }
                        }
                      }
                    },
                    child: Card(
                      elevation: 3,
                      color: Color(0xFFffefd6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.only(topRight: Radius.circular(10), topLeft: Radius.circular(10)),
                              child: CachedNetworkImage(
                                imageUrl: data.image,
                                fit: BoxFit.cover,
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
                              data.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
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
            ],
          ],
        ),
      ),
    );
  }
}
