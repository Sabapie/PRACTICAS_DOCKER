import 'package:postgres/postgres.dart';

import '../database/postgres/postgres_database.dart';

class CatalogRepository {
  final PostgresDatabase _database;

  CatalogRepository(this._database);

  Future<List<Map<String, dynamic>>> findProducts({
    bool favoritesOnly = false,
  }) async {
    final result = await _database.pool.execute(
      favoritesOnly
          ? '''
            SELECT id, name, sku, description, price, is_favorite,
                   store_id, created_at
            FROM public.products
            WHERE is_favorite = TRUE
            ORDER BY id
            '''
          : '''
            SELECT id, name, sku, description, price, is_favorite,
                   store_id, created_at
            FROM public.products
            ORDER BY id
            ''',
    );

    return result.map((row) => row.toColumnMap()).toList();
  }

  Future<List<Map<String, dynamic>>> findStoresByLocality(
    int localityId,
  ) async {
    final result = await _database.pool.execute(
      Sql.named('''
        SELECT id, name, description, address, phone, locality_id, created_at
        FROM public.stores
        WHERE locality_id = @localityId
        ORDER BY id
        '''),
      parameters: {'localityId': localityId},
    );

    return result.map((row) => row.toColumnMap()).toList();
  }

  Future<Map<String, dynamic>> createProduct({
    required int storeId,
    required String name,
    required num price,
    String? sku,
    String? description,
  }) async {
    final result = await _database.pool.execute(
      Sql.named('''
        INSERT INTO public.products (name, sku, description, price, store_id)
        VALUES (@name, @sku, @description, @price, @storeId)
        RETURNING id, name, sku, description, price, is_favorite,
                  store_id, created_at
        '''),
      parameters: {
        'name': name,
        'sku': sku,
        'description': description,
        'price': price,
        'storeId': storeId,
      },
    );

    return result.first.toColumnMap();
  }

  Future<Map<String, dynamic>?> markProductAsFavorite(int productId) async {
    final result = await _database.pool.execute(
      Sql.named('''
        UPDATE public.products
        SET is_favorite = TRUE
        WHERE id = @productId
        RETURNING id, name, sku, description, price, is_favorite,
                  store_id, created_at
        '''),
      parameters: {'productId': productId},
    );

    return result.isEmpty ? null : result.first.toColumnMap();
  }
}
