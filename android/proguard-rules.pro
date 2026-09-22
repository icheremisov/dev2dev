# devtodev SDK ProGuard rules
-keep class com.devtodev.** { *; }
-dontwarn com.devtodev.**

# Google Mobile Services — только то, что devtodev трогает сам.
#
# Широкий `-keep class com.google.android.gms.** { *; }` здесь быть не должен:
# consumer-правила уходят в каждое приложение с плагином и запрещают R8
# сжимать, оптимизировать и обфусцировать ВЕСЬ GMS (в игре с рекламой это
# около 15% dex-кода и главный вклад в низкие проценты DEX-оптимизации в
# Play Console). Классы GMS несут собственные consumer-правила, а SDK devtodev
# (android-google) обращается к рекламному идентификатору прямыми вызовами,
# которые R8 видит сам. Точечный keep ниже — страховка на эту точку входа.
-keep class com.google.android.gms.ads.identifier.AdvertisingIdClient { *; }
-keep class com.google.android.gms.ads.identifier.AdvertisingIdClient$Info { *; }
-dontwarn com.google.android.gms.**

# Install Referrer: devtodev проверяет наличие клиента через Class.forName.
-keep class com.android.installreferrer.api.** { *; }
-dontwarn com.android.installreferrer.**
