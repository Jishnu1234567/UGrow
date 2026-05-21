# ugrow

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

# UGrow - Frontend Mobile & Web Application

UGrow is a highly customizable fitness and nutrition tracker built using Flutter. This repository contains the complete frontend architecture, layout engines, and dynamic theme configurations.

## 🚀 Core Features Included
- **Dynamic Theme Engine:** Extracting custom app palettes directly from images via Palette Generator.
- **Real-Time UI:** Animated Calorie Progress Ring custom painter.
- **Local Persistence Layer:** Ready-made Hive local database hooks (IndexedDB on Web) keeping Guest Mode data alive across sessions.
- **Scanning Simulator:** Pre-built mock UI pipelines mimicking Barcode and Nutrition Label parsing.

## 🛠️ Tech Stack & Architecture
- **Framework:** Flutter (Web & Mobile cross-compatible)
- **State Management:** Provider
- **Local Database:** Hive / Hive Flutter

## 🏁 How to Run the Frontend Natively
1. Ensure you have the Flutter SDK installed (`stable` branch).
2. Clone the repository.
3. Install dependencies:
   ```bash
   flutter pub get