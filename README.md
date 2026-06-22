# Conversor Divisas

Aplicación móvil para conversión de **Bolívares (Bs)** a **Dólares (USD)** y **Euros (EUR)**, y viceversa.

## 🚀 Features

- Conversión Bs ↔ USD / Bs ↔ EUR en tiempo real
- Tasas actualizadas desde el **Banco Central de Venezuela** vía API del Banco de Venezuela
- Modo **claro y oscuro** (toggle manual)
- Diseño minimalista con Material Design 3
- Pull-to-refresh para actualizar tasas

## 📱 Plataformas

| Plataforma | Soporte | Build |
|---|---|---|
| **Android** | ✅ | `flutter build apk --release --split-per-abi` |
| **iOS** | ✅ | `flutter build ios --release` (requiere macOS + Xcode) |

## 🔧 Stack

- **Flutter** 3.32.0 (Dart 3.8.0)
- **Provider** para manejo de estado
- **http** package para llamadas API

## 📡 API

Endpoint: `https://www.bancodevenezuela.com/files/tasas/tasas2.json`

```json
{
  "menudeo": {
    "compra": {
      "dolares": "612,4332",
      "euros": "702,4241"
    }
  }
}
```

## 📱 Android — APK generados

| Archivo | Tamaño | Para |
|---|---|---|
| `app-arm64-v8a-release.apk` | ~7 MB | ✅ Celular moderno (64-bit) |
| `app-armeabi-v7a-release.apk` | ~6.5 MB | Celular antiguo (32-bit) |
| `app-x86_64-release.apk` | ~7.2 MB | Emulador / Tablet |
| `app-release.apk` | ~20 MB | Universal (sin split) |

Los APKs están en `build/app/outputs/flutter-apk/`

## 🏗️ Estructura del proyecto

```
lib/
├── main.dart                         # Entry point + toda la UI
├── api/
│   └── exchange_rate_service.dart    # HTTP fetch de tasas
├── models/
│   ├── conversion_mode.dart          # Enum Bs→USD, USD→Bs, etc.
│   └── exchange_rate.dart            # Modelo + parseo formato venezolano
├── providers/
│   └── currency_provider.dart        # Estado y lógica de conversión
└── theme/
    └── app_theme.dart                # Temas claro/oscuro

android/
└── app/src/main/AndroidManifest.xml  # Permiso INTERNET + seguridad de red

ios/
└── Runner/Info.plist                 # NSAppTransportSecurity para BDV
```

## 💻 Desarrollo

### Requisitos
- **Flutter SDK** (incluido en el proyecto en `./flutter/`)
- **Android SDK** (incluido en `./android-sdk/`)
- **JDK 17+** (Eclipse Temurin)
- **macOS + Xcode** (solo para build iOS)

### Build Android (desde Windows)
```bash
# Exportar variables de entorno
export FLUTTER_HOME=./flutter
export ANDROID_HOME=./android-sdk
export JAVA_HOME="/c/Program Files/Eclipse Adoptium/jdk-17.0.19.10-hotspot"
export PATH="$FLUTTER_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$JAVA_HOME/bin:$PATH"

# Dependencias
flutter pub get

# APK release (split por ABI)
flutter build apk --release --split-per-abi

# APK universal
flutter build apk --release
```

### Build iOS (requiere macOS)
```bash
# En una Mac con Xcode
cd ~/Desktop/Silva/apk-divisas
flutter pub get
flutter build ios --release --no-codesign
# Luego abrir ios/Runner.xcworkspace en Xcode para firmar y archivar
```

## 📝 Notas

- Las tasas se obtienen del endpoint de **menudeo.compra** del BCV
- Se requiere conexión a internet para obtener tasas actualizadas
- El APK no requiere permisos especiales (solo INTERNET)
- iOS: requiere cuenta de Apple Developer para distribuir
