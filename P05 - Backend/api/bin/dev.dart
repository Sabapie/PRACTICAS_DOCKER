/*import 'package:backend_docker_api/server.dart';
import 'package:shelf_hotreload/shelf_hotreload.dart';

void main() {
  withHotreload(() => startServer());
}*/

import 'package:backend_docker_api/server.dart';

Future<void> main() async {
  await startServer();
}