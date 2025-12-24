import 'dart:developer';

import 'package:hive/hive.dart';

import '../../models/book_models/categories_with_books_model.dart';

class LocalBookService {
  static const String _boxName = "bookDb";
  static const String _dataKey = "bookData";

  // Box get karo
  Box _getBox() => Hive.box(_boxName);

  Future<void> syncCategories({
    required CategoriesWithBooks apiData,
  }) async {
    final box = _getBox();
    final localData = box.get(_dataKey) as CategoriesWithBooks?;

    /// First time
    if (localData == null) {
      await box.put(_dataKey, apiData);
      await box.flush();
      return;
    }

    final syncedCategories = _syncCategoryList(
      local: localData.data,
      api: apiData.data,
    );

    final newData = CategoriesWithBooks(
      status: apiData.status,
      message: apiData.message,
      data: syncedCategories,
    );

    await box.put(_dataKey, newData);
    await box.flush();
  }

  CategoriesWithBooks? getAllBooksData() {
    try {
      final box = _getBox();
      final data = box.get(_dataKey) as CategoriesWithBooks?;
      log("Retrieved data. Total Books: ${data?.data.length}");
      return data;
    } catch (e) {
      log("Error getting data: $e");
      return null;
    }
  }

  Future<void> clearAllData() async {
    try {
      final box = _getBox();
      await box.clear();
      log("All data cleared");
    } catch (e) {
      log("Error clearing data: $e");
    }
  }

  List<Category> _syncCategoryList({
    required List<Category> local,
    required List<Category> api,
  }) {
    final Map<int, Category> localMap = {
      for (final c in local) c.id: c
    };

    final Map<int, Category> apiMap = {
      for (final c in api) c.id: c
    };

    /// START with local data
    final Map<int, Category> finalMap = Map.from(localMap);

    for (final entry in apiMap.entries) {
      final id = entry.key;
      final apiCat = entry.value;

      /// DELETE
      if (apiCat.isDelete == 1) {
        finalMap.remove(id);
        continue;
      }

      /// UPDATE
      if (finalMap.containsKey(id)) {
        final localCat = finalMap[id]!;

        finalMap[id] = Category(
          id: localCat.id,
          name: apiCat.name,
          image: apiCat.image,
          pdf: apiCat.pdf,
          isDelete: apiCat.isDelete,
          books: _syncBookList(
            local: localCat.books,
            api: apiCat.books,
          ),
          children: _syncCategoryList(
            local: localCat.children,
            api: apiCat.children,
          ),
        );
      }
      /// ADD NEW
      else {
        finalMap[id] = apiCat;
      }
    }

    return finalMap.values.toList();
  }

  List<Book> _syncBookList({
    required List<Book> local,
    required List<Book> api,
  }) {
    final Map<int, Book> localMap = {
      for (final b in local) b.id: b
    };

    final Map<int, Book> apiMap = {
      for (final b in api) b.id: b
    };

    final Map<int, Book> finalMap = Map.from(localMap);

    for (final entry in apiMap.entries) {
      final id = entry.key;
      final apiBook = entry.value;

      if (apiBook.isDelete == 1) {
        finalMap.remove(id);
        continue;
      }

      if (finalMap.containsKey(id)) {
        finalMap[id] = Book(
          id: apiBook.id,
          title: apiBook.title,
          image: apiBook.image,
          pdf: apiBook.pdf,
          isDelete: apiBook.isDelete,
          descriptions: apiBook.descriptions,
        );
      } else {
        finalMap[id] = apiBook;
      }
    }

    return finalMap.values.toList();
  }




}