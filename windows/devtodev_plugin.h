#ifndef FLUTTER_PLUGIN_DEVTODEV_PLUGIN_H_
#define FLUTTER_PLUGIN_DEVTODEV_PLUGIN_H_

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>

#include <memory>

namespace devtodev {

class DevtodevPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  DevtodevPlugin();

  virtual ~DevtodevPlugin();

  // Disallow copy and assign.
  DevtodevPlugin(const DevtodevPlugin&) = delete;
  DevtodevPlugin& operator=(const DevtodevPlugin&) = delete;

 private:
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
};

}  // namespace devtodev

#endif  // FLUTTER_PLUGIN_DEVTODEV_PLUGIN_H_


