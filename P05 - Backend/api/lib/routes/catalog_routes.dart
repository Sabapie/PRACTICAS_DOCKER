import 'dart:io';

import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../services/catalog_service.dart';
import '../utils/json_response.dart';

void registerCatalogRoutes(Router router, CatalogService service) {
  router.get('/api/products', (Request request) async {
    try {
      final products = await service.getProducts();
      return jsonResponse({
        'total': products.length,
        'data': products.map(_jsonRow).toList(),
      });
    } catch (error) {
      return _handleCatalogError(error);
    }
  });

  router.get('/api/products/favorites', (Request request) async {
    try {
      final products = await service.getProducts(favoritesOnly: true);
      return jsonResponse({
        'total': products.length,
        'data': products.map(_jsonRow).toList(),
      });
    } catch (error) {
      return _handleCatalogError(error);
    }
  });

  router.get('/api/localities/<localityId>/stores', (
    Request request,
    String localityId,
  ) async {
    final id = int.tryParse(localityId);
    if (id == null) {
      return _invalidIdResponse();
    }

    try {
      final stores = await service.getStoresByLocality(id);
      return jsonResponse({
        'total': stores.length,
        'data': stores.map(_jsonRow).toList(),
      });
    } on ArgumentError catch (error) {
      return _argumentErrorResponse(error);
    } catch (error) {
      return _handleCatalogError(error);
    }
  });

  router.post('/api/stores/<storeId>/products', (
    Request request,
    String storeId,
  ) async {
    final id = int.tryParse(storeId);
    if (id == null) {
      return _invalidIdResponse();
    }

    final query = request.url.queryParameters;
    final name = query['name'];
    final rawPrice = query['price'];
    final price = rawPrice == null ? null : num.tryParse(rawPrice);
    final sku = query['sku'];
    final description = query['description'];

    if (name == null || price == null) {
      return jsonResponse({
        'error':
            'Se requieren name y price en la URL; sku y description son opcionales.',
      }, statusCode: 400);
    }

    try {
      final product = await service.addProductToStore(
        storeId: id,
        name: name,
        price: price,
        sku: sku,
        description: description,
      );
      return jsonResponse({'data': _jsonRow(product)}, statusCode: 201);
    } on ArgumentError catch (error) {
      return _argumentErrorResponse(error);
    } catch (error) {
      return _handleCatalogError(error);
    }
  });

  router.put('/api/products/<productId>/favorite', (
    Request request,
    String productId,
  ) async {
    final id = int.tryParse(productId);
    if (id == null) {
      return _invalidIdResponse();
    }

    try {
      final product = await service.addProductToFavorites(id);
      if (product == null) {
        return jsonResponse({
          'error': 'Producto no encontrado.',
        }, statusCode: 404);
      }

      return jsonResponse({'data': _jsonRow(product)});
    } on ArgumentError catch (error) {
      return _argumentErrorResponse(error);
    } catch (error) {
      return _handleCatalogError(error);
    }
  });
}

Map<String, dynamic> _jsonRow(Map<String, dynamic> row) {
  return row.map(
    (key, value) => MapEntry(
      key,
      value is DateTime ? value.toUtc().toIso8601String() : value,
    ),
  );
}

Response _invalidIdResponse() {
  return jsonResponse({
    'error': 'El identificador no es válido.',
  }, statusCode: 400);
}

Response _argumentErrorResponse(ArgumentError error) {
  return jsonResponse({'error': error.message.toString()}, statusCode: 400);
}

Response _handleCatalogError(Object error) {
  stderr.writeln('Error en CatalogRepository/CatalogService: $error');

  if (error is ServerException && error.code == '23503') {
    return jsonResponse({
      'error': 'La tienda indicada no existe.',
    }, statusCode: 400);
  }

  if (error is ServerException && error.code == '23505') {
    return jsonResponse({
      'error': 'Ya existe un producto con ese SKU.',
    }, statusCode: 409);
  }

  return jsonResponse({
    'error': 'Error interno del servidor.',
  }, statusCode: 500);
}
