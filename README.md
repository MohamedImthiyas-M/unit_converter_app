# Unit Converter with Navigation

![Flutter](https://img.shields.io/badge/Flutter-Material%203-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![Project](https://img.shields.io/badge/InternCircle-Project%2004-D97706)

A multi-screen Flutter unit converter featuring a home menu and one reusable data-driven `ConverterPage` for **Length**, **Weight**, and **Temperature** conversions using `Navigator.push` / `Navigator.pop`.

## Preview

<!-- Upload your screenshots to the repo root as home.png and converter.png -->
<p align="center">
  <img src="home.png" alt="Home menu screen" width="280" />
  &nbsp;&nbsp;
  <img src="converter.png" alt="Unit converter screen" width="280" />
</p>

## Features

- Multi-screen navigation with `Navigator.push` and `Navigator.pop` (plus automatic `AppBar` back arrow)
- **Single reusable `ConverterPage`** driven by `ConverterConfig` data instead of duplicating screens
- `DropdownButton` menus for **From** and **To** units with a one-tap **Swap** button
- Pure conversion functions kept outside widgets:
  - Linear base-unit factor conversion for **Length** (`m`) and **Weight** (`kg`)
  - Formula-based conversion for **Temperature** (`°C`, `°F`, `K`)
- Friendly validation error message when non-numeric input is entered
- Rounding applied only at display time (up to 4 decimals, trailing zeros stripped)
- Built-in `assert()` checks executed in `main()` before launching the app
- Zero third-party package dependencies (runs directly in DartPad)

## Assertions Verified in `main()`

```dart
assert((convertByFactor(1, 'km', 'm', lengthUnits) - 1000).abs() < 0.0001);
assert((convertByFactor(1, 'mile', 'm', lengthUnits) - 1609.344).abs() < 0.0001);
assert((convertByFactor(100, 'cm', 'm', lengthUnits) - 1).abs() < 0.0001);
assert((convertByFactor(1, 'kg', 'g', weightUnits) - 1000).abs() < 0.0001);
assert((convertByFactor(1, 'lb', 'kg', weightUnits) - 0.45359237).abs() < 0.0001);
assert((convertTemperature(0, '°C', '°F') - 32).abs() < 0.0001);
assert((convertTemperature(100, '°C', '°F') - 212).abs() < 0.0001);
assert((convertTemperature(32, '°F', '°C') - 0).abs() < 0.0001);
assert((convertTemperature(0, '°C', 'K') - 273.15).abs() < 0.0001);
```

## Project Structure

```text
unit_converter_app/
├── lib/
│   └── main.dart             # Complete multi-screen Flutter app (DartPad-ready)
├── analysis_options.yaml     # Flutter lint configuration
├── pubspec.yaml              # Package metadata & SDK constraints
├── home.png                  # Home menu screenshot (add on upload)
├── converter.png             # Converter screen screenshot (add on upload)
└── README.md                 # Project documentation & assertions
```

## Run in DartPad

1. Open [dartpad.dev](https://dartpad.dev) and select **New** → **Flutter**.
2. Replace the sample code with the contents of [`lib/main.dart`](lib/main.dart).
3. Click **Run**.

## Run Locally

```bash
git clone https://github.com/MohamedImthiyas-M/unit_converter_app.git
cd unit_converter_app
flutter pub get
flutter run
```

## Requirements Checklist

- [x] `Navigator.push` and `Navigator.pop` between screens
- [x] `DropdownButton` menus for selecting units
- [x] Pure conversion functions verified with assertions
- [x] Single shared `ConverterPage` reused for Length, Weight, and Temperature
- [x] Invalid input displays a clear error message
