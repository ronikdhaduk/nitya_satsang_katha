import 'package:animated_search/animated_search.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cached_pdfview/flutter_cached_pdfview.dart';
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:nitya_satsang_katha/utils/utils.dart';
import 'package:provider/provider.dart';

import '../../component/app_bar_controller/app_bar_controller.dart';
import '../../component/expandable_fab_widget.dart';
import '../../component/html_highlighter_provider.dart';
import '../../component/html_text_highlighter.dart';
import '../../models/book_models/categories_with_books_model.dart';
import '../../utils/app_color_const.dart';

class BookDescriptionPage extends StatefulWidget {
  final Book book;

  const BookDescriptionPage({super.key, required this.book});

  @override
  State<BookDescriptionPage> createState() => _BookDescriptionPageState();
}

class _BookDescriptionPageState extends State<BookDescriptionPage> with TickerProviderStateMixin, AppBarControllerMixin {
  double fontSizeBookDetails = 16.0;

  TextAlign textAlignBookDetails = TextAlign.justify;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    initAppBarController();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: SlideTransition(
          position: offsetAnimation,
          child: AppBar(
            backgroundColor: AppColorConst.primaryColor,
            foregroundColor: Colors.white,
            title: Text(widget.book.title, style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: toggleAppBar,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  top: showAppBar ? kToolbarHeight + MediaQuery.of(context).padding.top : 0,
                  left: 8,
                  right: 8,
                  bottom: 8,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 30),
                      if (widget.book.image.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: CachedNetworkImage(
                              imageUrl: widget.book.image,
                              height: size.height * 0.30,
                              width: double.infinity,
                              fit: BoxFit.contain,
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
                      ],
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(widget.book.title, style: TextStyle(fontWeight: FontWeight.bold, color: AppColorConst.primaryColor, fontSize: 25)),
                      ),
                      ListView.builder(
                        itemCount: widget.book.descriptions.length,
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        itemBuilder: (context, index) {

                          String cleanHtml =
                              widget.book.descriptions[index].content?.replaceAll(RegExp(r"text-align\s*:\s*[a-zA-Z]+;?"), "").replaceAll(RegExp(r"font-size\s*:\s*\d+(\.\d+)?pt;?"), "") ?? "";

                          return Padding(
                            padding: const EdgeInsets.symmetric(/*horizontal: 8.0,*/ vertical: 5),
                            child: /*HtmlTextHighlighter*/HtmlTextHighlighterStateless(
                              key: ValueKey('highlighter_book_${widget.book.descriptions[index].id}_${index}'),
                              htmlText: cleanHtml,
                              textSize: fontSizeBookDetails,
                              textAlign: textAlignBookDetails,
                              documentKey: 'document_book_${widget.book.descriptions[index].id}_${index}',
                              isBookSearch: false,
                            ),
                          );
                        },
                      ),
                      if (widget.book.pdf.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColorConst.primaryColor,
                                  foregroundColor: Colors.white,
                                  fixedSize: Size(size.width, 50),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                              onPressed: () {
                                if (widget.book.pdf != "" && widget.book.pdf.isNotEmpty) {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => PdfViewBooks(
                                                pdfUrl: widget.book.pdf,
                                                title: widget.book.title,
                                              )));
                                } else {
                                  Utils.showToastErrorMessage("No pdf found!", context);
                                }
                              },
                              child: Text(
                                "View Pdf Book",
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              )),
                        ),
                      ],
                      SizedBox(
                        height: size.height * 0.05,
                      )
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Visibility(
          visible: showAppBar,
          child: ReusableExpandableFab(
            fontSize: fontSizeBookDetails,
            onFontSizeChanged: (newSize) {
              setState(() => fontSizeBookDetails = newSize);
              final provider = context.read<HtmlHighlighterProvider>();
              provider.updateTextSize(newSize);
            },
            textAlign: textAlignBookDetails,
            textAlignChanged: (align) {
              setState(() {
                textAlignBookDetails = align;
              });
              final provider = context.read<HtmlHighlighterProvider>();
              provider.updateTextAlign(align);
            },
          )),
      floatingActionButtonLocation: ExpandableFab.location,
    );
  }
}

class PdfViewBooks extends StatelessWidget {
  final String pdfUrl, title;

  const PdfViewBooks({super.key, required this.pdfUrl, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColorConst.primaryColor,
        foregroundColor: Colors.white,
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: PDF().cachedFromUrl(
        pdfUrl,
        placeholder: (progress) => Center(child: Text("$progress%")),
        errorWidget: (error) => Center(child: Text(error.toString())),
      ),
    );
  }
}
