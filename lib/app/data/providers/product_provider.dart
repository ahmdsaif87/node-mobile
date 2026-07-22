import '../../services/api_service.dart';
import '../models/product_model.dart';
import '../../helpers/database_helper.dart';

class ProductProvider {
  Future<List<Product>> getProducts() async {
    try {
      final response = await ApiService.get('/products');
      final products = response['data'] as List? ?? [];
      final result = products.map((e) => Product.fromMap(e)).toList();
      // Cache to SQLite (skip on web)
      if (DatabaseHelper.instance.isAvailable) {
        await DatabaseHelper.instance.cacheProducts(products.cast<Map<String, dynamic>>());
      }
      return result;
    } catch (e) {
      print('API error: $e');
      // Fallback to SQLite cache (skip on web)
      if (DatabaseHelper.instance.isAvailable) {
        try {
          final cached = await DatabaseHelper.instance.getCachedProducts();
          if (cached.isNotEmpty) return cached.map((e) => Product.fromMap(e)).toList();
        } catch (_) {}
      }
      return [];
    }
  }
}
