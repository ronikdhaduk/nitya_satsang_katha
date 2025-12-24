import 'dart:developer';
import '../../data/network/network_api_services.dart';
import '../../models/book_models/categories_with_books_model.dart';
import '../../utils/app_url.dart';

class BookRepository {
  final _api = NetworkApiServices();

  Future<CategoriesWithBooks> categoriesWithBooks({required String lastTimeAllCategoriesWithBooks})async{
    final response = await _api.postApi(url: AppUrl.allCategoriesWithBooks, data: {
      "last_time" : "$lastTimeAllCategoriesWithBooks"
    }, isHeaders: true);
    log("CategoriesWithBooks response==> $response");
    return CategoriesWithBooks.fromJson(response);
  }
}