import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'devtodev_web.dart';

/// Регистрация Web плагина
void registerWebPlugin(Registrar registrar) {
  DevtodevWeb.registerWith(registrar);
}
