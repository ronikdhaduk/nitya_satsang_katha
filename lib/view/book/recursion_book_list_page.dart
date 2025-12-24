import 'package:animated_search/animated_search.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../models/book_models/categories_with_books_model.dart';
import '../../utils/app_color_const.dart';
import 'book_description_page.dart';

class RecursionBookListPage extends StatelessWidget {
  final List<Book> booksList;

  const RecursionBookListPage({super.key, required this.booksList});

  @override
  Widget build(BuildContext context) {
    final imageItems = booksList.where((b) => (b.image ?? "").trim().isNotEmpty).toList();
    final noImageItems = booksList.where((b) => (b.image ?? "").trim().isEmpty).toList();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColorConst.primaryColor,
        foregroundColor: Colors.white,
        title: Text(
          "Book List",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if(noImageItems.isNotEmpty)...[
              ListView.builder(
                itemCount: noImageItems.length,
                padding: const EdgeInsets.all(15),
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  final book = noImageItems[index];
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
                      title: Text(book.title ?? "", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColorConst.primaryColor)),
                      trailing: Icon(
                        Icons.arrow_forward,
                        color: AppColorConst.primaryColor,
                      ),
                      onTap: (){
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BookDescriptionPage(
                                book: Book(id: book.id, title: book.title, descriptions: book.descriptions, image: book.image, isDelete: book.isDelete, pdf: book.pdf),
                              ),
                            ));
                      },
                    ),
                  );
                },
              ),
            ],

            if (imageItems.isNotEmpty) ...[
              GridView.builder(
                itemCount: imageItems.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.7,
                ),
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  final book = imageItems[index];
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BookDescriptionPage(
                                book: Book(id: book.id, title: book.title, descriptions: book.descriptions, isDelete: book.isDelete, image: book.image, pdf: book.pdf),
                              ),
                            ));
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
                                  imageUrl: book.image,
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
                                book.title,
                                textAlign: TextAlign.center,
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
              ),
            ],


          ],
        ),
      ),
    );
  }
}
