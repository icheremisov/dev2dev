#include "devtodev_plugin.h"

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter/standard_method_codec.h>

#include <memory>
#include <sstream>
#include <string>
#include <map>

namespace devtodev {

// static
void DevtodevPlugin::RegisterWithRegistrar(
    flutter::PluginRegistrarWindows *registrar) {
  auto channel =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          registrar->messenger(), "devtodev",
          &flutter::StandardMethodCodec::GetInstance());

  auto plugin = std::make_unique<DevtodevPlugin>();

  channel->SetMethodCallHandler(
      [plugin_pointer = plugin.get()](const auto &call, auto result) {
        plugin_pointer->HandleMethodCall(call, std::move(result));
      });

  registrar->AddPlugin(std::move(plugin));
}

DevtodevPlugin::DevtodevPlugin() {}

DevtodevPlugin::~DevtodevPlugin() {}

void DevtodevPlugin::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue> &method_call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  const std::string& method_name = method_call.method_name();

  if (method_name == "initialize") {
    const auto* arguments = std::get_if<flutter::EncodableMap>(method_call.arguments());
    if (!arguments) {
      result->Error("INVALID_ARGUMENT", "Invalid arguments");
      return;
    }

    auto app_key_it = arguments->find(flutter::EncodableValue("applicationKey"));
    if (app_key_it == arguments->end()) {
      result->Error("INVALID_ARGUMENT", "applicationKey is required");
      return;
    }

    const std::string* app_key = std::get_if<std::string>(&app_key_it->second);
    if (!app_key) {
      result->Error("INVALID_ARGUMENT", "applicationKey must be a string");
      return;
    }

    // TODO: Initialize devtodev SDK for Windows
    // This requires integration with DevToDev.Analytics NuGet package
    // For now, we'll just return success
    result->Success();
  } else if (method_name == "setUserId") {
    const auto* arguments = std::get_if<flutter::EncodableMap>(method_call.arguments());
    if (!arguments) {
      result->Error("INVALID_ARGUMENT", "Invalid arguments");
      return;
    }

    auto user_id_it = arguments->find(flutter::EncodableValue("userId"));
    if (user_id_it == arguments->end()) {
      result->Error("INVALID_ARGUMENT", "userId is required");
      return;
    }

    const std::string* user_id = std::get_if<std::string>(&user_id_it->second);
    if (!user_id) {
      result->Error("INVALID_ARGUMENT", "userId must be a string");
      return;
    }

    // TODO: Call DTDAnalytics.setUserId
    result->Success();
  } else if (method_name == "setCurrentLevel") {
    const auto* arguments = std::get_if<flutter::EncodableMap>(method_call.arguments());
    if (!arguments) {
      result->Error("INVALID_ARGUMENT", "Invalid arguments");
      return;
    }

    auto level_it = arguments->find(flutter::EncodableValue("level"));
    if (level_it == arguments->end()) {
      result->Error("INVALID_ARGUMENT", "level is required");
      return;
    }

    const int64_t* level = std::get_if<int64_t>(&level_it->second);
    if (!level) {
      result->Error("INVALID_ARGUMENT", "level must be an integer");
      return;
    }

    // TODO: Call DTDAnalytics.setCurrentLevel
    result->Success();
  } else if (method_name == "setTrackingAvailability") {
    const auto* arguments = std::get_if<flutter::EncodableMap>(method_call.arguments());
    if (!arguments) {
      result->Error("INVALID_ARGUMENT", "Invalid arguments");
      return;
    }

    auto status_it = arguments->find(flutter::EncodableValue("status"));
    if (status_it == arguments->end()) {
      result->Error("INVALID_ARGUMENT", "status is required");
      return;
    }

    const std::string* status = std::get_if<std::string>(&status_it->second);
    if (!status) {
      result->Error("INVALID_ARGUMENT", "status must be a string");
      return;
    }

    // TODO: Call DTDAnalytics.setTrackingAvailability
    result->Success();
  } else if (method_name == "coppaControlEnable") {
    // TODO: Call DTDAnalytics.coppaControlEnable
    result->Success();
  } else if (method_name == "customEvent") {
    const auto* arguments = std::get_if<flutter::EncodableMap>(method_call.arguments());
    if (!arguments) {
      result->Error("INVALID_ARGUMENT", "Invalid arguments");
      return;
    }

    auto event_name_it = arguments->find(flutter::EncodableValue("eventName"));
    if (event_name_it == arguments->end()) {
      result->Error("INVALID_ARGUMENT", "eventName is required");
      return;
    }

    const std::string* event_name = std::get_if<std::string>(&event_name_it->second);
    if (!event_name) {
      result->Error("INVALID_ARGUMENT", "eventName must be a string");
      return;
    }

    // TODO: Call DTDAnalytics.customEvent
    result->Success();
  } else if (method_name == "currencyAccrual") {
    // TODO: Implement currencyAccrual
    result->Success();
  } else if (method_name == "currencyPurchase") {
    // TODO: Implement currencyPurchase
    result->Success();
  } else if (method_name == "levelUp") {
    // TODO: Implement levelUp
    result->Success();
  } else if (method_name == "tutorialBegin") {
    // TODO: Implement tutorialBegin
    result->Success();
  } else if (method_name == "tutorialComplete") {
    // TODO: Implement tutorialComplete
    result->Success();
  } else if (method_name == "setUserAttributes") {
    // TODO: Implement setUserAttributes
    result->Success();
  } else if (method_name == "getPushToken") {
    // TODO: Implement getPushToken
    result->Success(flutter::EncodableValue(nullptr));
  } else if (method_name == "sendPushToken") {
    // TODO: Implement sendPushToken
    result->Success();
  } else {
    result->NotImplemented();
  }
}

}  // namespace devtodev


