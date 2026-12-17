import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'routes/health_routes.dart';
import 'routes/user_routes.dart';
import 'routes/catalog_routes.dart';

import 'services/users_service.dart';
import 'services/catalog_service.dart';

Handler createHandler({
  required UsersService usersService,
  required CatalogService catalogService,
}) {
  // Crear el router.
  final router = Router(
    notFoundHandler: (Request request) {
      return Response(404, body: 'Ruta no encontrada: /${request.url.path}');
    },
  );

  // Registrar las rutas.
  registerHealthRoutes(router);

  registerUserRoutes(router, usersService);

  registerCatalogRoutes(router, catalogService);

  // Construir la aplicación Shelf.
  return const Pipeline().addMiddleware(logRequests()).addHandler(router.call);
}
