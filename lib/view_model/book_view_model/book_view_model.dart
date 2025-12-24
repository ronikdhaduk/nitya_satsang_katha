import 'dart:async';
import 'dart:developer';

import 'package:animated_search/animated_search.dart';
import 'package:nitya_satsang_katha/data/response/api_response.dart';
import 'package:nitya_satsang_katha/repository/book_repository/book_repository.dart';
import 'package:nitya_satsang_katha/view_model/book_view_model/local_book_service.dart';

import '../../models/book_models/categories_with_books_model.dart';
import '../../utils/local_data.dart';
import '../../utils/utils.dart';


class BookViewModel extends ChangeNotifier {
  final repo = BookRepository();
  // final localDataBookWithCategories = LocalDataBookWithCategories();
  final LocalBookService _localBookService = LocalBookService();
  ApiResponse<List<Category>> categoriesWithBooksData = ApiResponse.loading();
  bool _isLoading = false;

  bool get isLoading => _isLoading;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void safeNotifyListeners() {
    if (!_disposed) notifyListeners();
  }

  String get dateTimeString => _dateTimeString;
  String _dateTimeString = '';

  FutureOr<void> categoriesWithBooksApi({required BuildContext context}) async {
    try {
      categoriesWithBooksData = ApiResponse.loading();
      _dateTimeString = Utils.getCurrentDateTime();
      safeNotifyListeners();
      log("last_time_allCategories==> ${localData.read("last_time_allCategories")}");
      final response = await repo.categoriesWithBooks(lastTimeAllCategoriesWithBooks:
      localData.read("last_time_allCategories") != null && localData.read("last_time_allCategories").toString().isNotEmpty ? localData.read("last_time_allCategories") : "");

      if (response.status == true) {
        categoriesWithBooksData = ApiResponse.loading();
        safeNotifyListeners();

        localData.write("last_time_allCategories", "$dateTimeString");
        final dataList = response.data ?? [];
        log("API Success. Items: ${dataList.length}");
        // Save to local storage
        await _localBookService.syncCategories(apiData: response);
        final offlineData = await _localBookService.getAllBooksData();
        if (offlineData?.data != null) {
          categoriesWithBooksData = ApiResponse.completed(offlineData?.data);
        } else {
          categoriesWithBooksData = ApiResponse.error("Local data not found");
        }

        // localDataBookWithCategories.saveCategoriesWithBooksDataToLocal(response.data);
      } else {
        log("API returned status false: ${response.message}");
        categoriesWithBooksData = ApiResponse.error(response.message);
        // final localDataList = localDataBookWithCategories.loadCategoriesWithBooksDataToLocal();
      }
    } catch (e) {
      // final localDataList = localDataBookWithCategories.loadCategoriesWithBooksDataToLocal();
      final localDataList = _localBookService.getAllBooksData();
      if (localDataList?.data.isNotEmpty ?? false) {
        categoriesWithBooksData = ApiResponse.completed(localDataList?.data);
      } else {
        categoriesWithBooksData = ApiResponse.error("Data Not Found!");
      }
      log(" Error categoriesWithBooksApi data loading: $e");
    }
    safeNotifyListeners();
  }

  /*FutureOr<void> categoriesWithBooksApi({required BuildContext context}) async {
    try {
      categoriesWithBooksData = ApiResponse.loading();
      safeNotifyListeners();
      final response = await repo.categoriesWithBooks();
      if (response.status == true) {
        categoriesWithBooksData = ApiResponse.completed(response.data);
        // Save to local
        localDataBookWithCategories.saveCategoriesWithBooksDataToLocal(response.data);
      } else {
        final localDataList = localDataBookWithCategories.loadCategoriesWithBooksDataToLocal();
        if (localDataList.isNotEmpty) {
          categoriesWithBooksData = ApiResponse.completed(localDataList);
        } else {
          categoriesWithBooksData = ApiResponse.error(response.message.toString());
        }
      }
    } catch (e) {
      final localDataList = localDataBookWithCategories.loadCategoriesWithBooksDataToLocal();
      if (localDataList.isNotEmpty) {
        categoriesWithBooksData = ApiResponse.completed(localDataList);
      } else {
        categoriesWithBooksData = ApiResponse.error(e.toString());
      }
      log(" Error categoriesWithBooksApi data loading: $e");
    }
    safeNotifyListeners();
  }*/
}
