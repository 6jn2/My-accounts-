<div align="center">

<img src="assets/logo.png" alt="My Accounts Logo" width="120" height="120" style="border-radius: 24px;"/>

# 📒 My Accounts — تطبيق إدارة الحسابات

**تطبيق Flutter احترافي لإدارة الحسابات والمعاملات المالية اليومية**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![SQLite](https://img.shields.io/badge/SQLite-Local_DB-003B57?style=for-the-badge&logo=sqlite&logoColor=white)](https://pub.dev/packages/sqflite)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)

</div>

---

## 🇸🇦 نظرة عامة

**My Accounts** تطبيق Flutter مصمم بالكامل للسوق العربي يمكّنك من إدارة حساباتك ومتابعة العمليات المالية اليومية بسهولة واحترافية. يعمل بالكامل بدون إنترنت ويحفظ بياناتك محلياً بشكل آمن.

### ✨ المميزات الرئيسية

| الميزة | الوصف |
|--------|-------|
| 📋 **العمليات اليومية** | تسجيل الديون والدفعات والمصروفات يومياً مع التنقل السريع بين التواريخ |
| 👤 **إدارة الحسابات** | إضافة وتعديل وحذف الحسابات مع عرض كشف حساب تفصيلي لكل عميل |
| 📊 **التقارير** | تقارير يومية وشهرية مع إمكانية الطباعة كـ PDF بدعم كامل للعربية |
| 💾 **النسخ الاحتياطي** | تصدير واستيراد البيانات بصيغة JSON لحماية معلوماتك |
| 🌙 **الوضع المظلم** | واجهة مظلمة أنيقة مريحة للعين |
| 🔤 **دعم العربية** | واجهة RTL كاملة مع خط Cairo وAmiri المناسبَين للعربية |

---

## 🇬🇧 Overview

**My Accounts** is a professional Flutter application tailored for the Arabic-speaking market. It allows you to manage your accounts and track daily financial transactions with ease — fully offline, with data stored securely on-device.

### ✨ Key Features

- 📋 **Daily Transactions** — Record dues, payments, and expenses with quick day-by-day navigation
- 👤 **Account Management** — Add, edit, and delete accounts with per-account statement view
- 📊 **Reports** — Daily & monthly reports with full Arabic PDF printing support
- 💾 **Backup & Restore** — Export/import data as JSON for data safety
- 🌙 **Dark Mode** — Sleek dark UI easy on the eyes
- 🔤 **Full Arabic (RTL) Support** — Cairo & Amiri fonts, complete right-to-left layout

---

## 📱 الشاشات / Screens

```
┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐
│  العمليات       │  │  الحسابات       │  │  التقارير       │  │  الإعدادات      │
│  Daily Ops      │  │  Accounts       │  │  Reports        │  │  Settings       │
│                 │  │                 │  │                 │  │                 │
│ • ديون / Dues   │  │ • قائمة         │  │ • يومي / Daily  │  │ • نسخ احتياطي  │
│ • دفعات / Pay   │  │ • كشف حساب     │  │ • شهري/Monthly  │  │ • استيراد       │
│ • خرج / Expense │  │ • بحث / Search  │  │ • PDF طباعة    │  │ • تصدير         │
└─────────────────┘  └─────────────────┘  └─────────────────┘  └─────────────────┘
```

---

## 🛠️ التقنيات المستخدمة / Tech Stack

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter` | SDK | Cross-platform UI framework |
| `sqflite` | ^2.3.0 | Local SQLite database |
| `provider` | ^6.1.1 | State management |
| `pdf` + `printing` | ^3.11.1 / ^5.13.1 | PDF generation & printing |
| `arabic_reshaper` + `bidi` | latest | Proper Arabic text in PDFs |
| `google_fonts` | ^6.1.0 | Cairo font |
| `intl` | ^0.20.2 | Date & number formatting |
| `file_picker` | ^8.0.0 | File import/export |
| `share_plus` | ^7.2.1 | Sharing reports |
| `path_provider` | ^2.1.1 | File system paths |

---

## 🏗️ هيكل المشروع / Project Structure

```
lib/
├── main.dart                    # Entry point
├── models/
│   ├── account.dart             # Account model
│   └── transaction.dart         # Transaction model (due / payment / expense)
├── database/
│   └── repository.dart          # SQLite CRUD operations
├── providers/
│   ├── account_provider.dart    # Accounts state management
│   ├── transaction_provider.dart# Transactions state management
│   └── report_provider.dart     # Reports state management
├── screens/
│   ├── main_navigation.dart     # Bottom navigation shell
│   ├── splash_screen.dart       # Splash / loading screen
│   ├── home_screen.dart         # Daily transactions screen
│   ├── transaction_form_screen.dart # Add/edit due & payment
│   ├── expense_form_screen.dart # Add/edit expense
│   ├── accounts_screen.dart     # Accounts list & search
│   ├── account_statement_screen.dart # Per-account statement
│   ├── reports_screen.dart      # Daily & monthly reports + PDF
│   └── settings_screen.dart     # Backup, restore, settings
├── services/
│   ├── pdf_service.dart         # PDF generation with Arabic support
│   └── backup_service.dart      # JSON backup & restore
└── utils/
    ├── theme.dart               # Dark theme & color palette
    ├── constants.dart           # App-wide constants
    └── number_to_text.dart      # Arabic number-to-words (e.g. for PDFs)
```

---

## 🚀 تثبيت وتشغيل المشروع / Getting Started

### المتطلبات / Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) >= 3.x
- Dart >= 3.9.2
- Android Studio / VS Code

### خطوات التثبيت / Installation

```bash
# 1. Clone the repository
git clone https://github.com/YOUR_USERNAME/My-accounts.git
cd My-accounts

# 2. Get dependencies
flutter pub get

# 3. Run the app
flutter run
```

### بناء APK للأندرويد / Build APK

```bash
flutter build apk --release
```

---

## 📋 قواعد البيانات / Database Schema

```sql
-- Accounts table
CREATE TABLE accounts (
  id        INTEGER PRIMARY KEY AUTOINCREMENT,
  name      TEXT NOT NULL,
  phone     TEXT,
  notes     TEXT,
  createdAt TEXT NOT NULL
);

-- Transactions table
CREATE TABLE transactions (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  accountId   INTEGER REFERENCES accounts(id),
  type        TEXT NOT NULL,   -- 'due' | 'payment' | 'expense'
  amount      REAL NOT NULL,
  description TEXT,
  date        TEXT NOT NULL
);
```

---

## 🤝 المساهمة / Contributing

المساهمات مرحب بها! يرجى فتح **Issue** أو **Pull Request** لأي اقتراح أو إصلاح.

Contributions are welcome! Feel free to open an **Issue** or submit a **Pull Request**.

---

## 📄 الرخصة / License

هذا المشروع مرخص بموجب رخصة MIT — راجع ملف [LICENSE](LICENSE) للتفاصيل.

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

<div align="center">
  صُنع بـ ❤️ لإدارة أفضل لحساباتك<br/>
  Made with ❤️ for better account management
</div>
