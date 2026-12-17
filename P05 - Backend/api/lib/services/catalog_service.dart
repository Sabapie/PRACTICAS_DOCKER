import '../repositories/catalog_repository.dart';

class CatalogService {
  final CatalogRepository _repository;

  CatalogService(this._repository);

  Future<List<Map<String, dynamic>>> getProducts({bool favoritesOnly = false}) {
    return _repository.findProducts(favoritesOnly: favoritesOnly);
  }

  Future<List<Map<String, dynamic>>> getStoresByLocality(int localityId) {
    _validateId(localityId, 'localidad');
    return _repository.findStoresByLocality(localityId);
  }

  Future<Map<String, dynamic>> addProductToStore({
    required int storeId,
    required String name,
    required num price,
    String? sku,
    String? description,
  }) {
    _validateId(storeId, 'tienda');

    final cleanName = name.trim();
    if (cleanName.isEmpty || cleanName.length > 100) {
      throw ArgumentError('El nombre debe tener entre 1 y 100 caracteres.');
    }

    if (!price.isFinite || price < 0 || price > 99999999.99) {
      throw ArgumentError('El precio debe estar entre 0 y 99999999.99.');
    }

    final cleanSku = sku?.trim();
    final cleanDescription = description?.trim();

    return _repository.createProduct(
      storeId: storeId,
      name: cleanName,
      price: price,
      sku: cleanSku == null || cleanSku.isEmpty ? null : cleanSku,
      description: cleanDescription == null || cleanDescription.isEmpty
          ? null
          : cleanDescription,
    );
  }

  Future<Map<String, dynamic>?> addProductToFavorites(int productId) {
    _validateId(productId, 'producto');
    return _repository.markProductAsFavorite(productId);
  }

  void _validateId(int id, String resource) {
    if (id <= 0) {
      throw ArgumentError('El identificador de $resource debe ser positivo.');
    }
  }
}
