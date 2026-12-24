import 'package:flutter/material.dart';

import 'app.dart';
import 'data/local_storage_repository.dart';
import 'data/stocka_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await LocalStorageRepository.create();
  final controller = StockaController(repository);
  await controller.initialize();
  runApp(StockaApp(controller: controller));
}
