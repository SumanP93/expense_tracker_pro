# 💰 Expense Tracker Pro

A **production-ready**, cross-platform personal finance management application built with **Flutter** and **Clean Architecture**. Track your income and expenses, set budgets, visualize spending trends, and manage your financial health — all stored locally on your device.

---

## 📋 Table of Contents

1. [Overview](#overview)
2. [Features](#features)
3. [Tech Stack](#tech-stack)
4. [Project Architecture](#project-architecture)
5. [Project Structure](#project-structure)
6. [Database Schema](#database-schema)
7. [How the App Works — Step by Step](#how-the-app-works--step-by-step)
   - [App Startup & Initialization](#1-app-startup--initialization)
   - [Home Screen](#2-home-screen)
   - [Adding a Transaction](#3-adding-a-transaction)
   - [Viewing All Transactions](#4-viewing-all-transactions)
   - [Managing Budgets](#5-managing-budgets)
   - [Analytics & Reports](#6-analytics--reports)
   - [Settings & Data Management](#7-settings--data-management)
8. [State Management Flow](#state-management-flow)
9. [Getting Started](#getting-started)
10. [Dependencies](#dependencies)
11. [Platform Support](#platform-support)

---

## Overview

**Expense Tracker Pro** is a fully offline, feature-rich personal finance app built to help users take control of their spending. It supports multiple platforms (Android, iOS, Windows, Linux) and stores all data locally using SQLite. The app uses **Clean Architecture** principles to ensure a scalable, testable, and maintainable codebase.

---

## Features

| Feature | Description |
|---|---|
| 📊 Dashboard | Visualize total balance, income, and expenses at a glance |
| ➕ Add Transaction | Log income or expenses with category, note, date |
| ✏️ Edit / Delete Transaction | Swipe to delete or tap to edit any transaction |
| 📁 Category System | 10 default categories with emoji icons and color codes |
| 💼 Budget Management | Set spending limits per category with alert thresholds |
| 📈 Analytics | Pie chart (category breakdown) and bar chart (daily trend) |
| 🌙 Dark Mode | Toggle between light and dark themes |
| 💾 Backup & Restore | Export/import all data as a JSON backup file |
| 📄 CSV Export | Export transactions to a `.csv` file for Excel |
| 🌍 Multi-currency | Support for INR, USD, EUR, GBP |
| 📱 Cross-platform | Runs on Android, iOS, Windows, and Linux |

---

## Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | Flutter (Dart) |
| **State Management** | Provider (`ChangeNotifier`) |
| **Dependency Injection** | GetIt (Service Locator) |
| **Local Database** | SQLite via `sqflite` + `sqflite_common_ffi` (desktop) |
| **Charts** | `fl_chart` |
| **Navigation** | Flutter Navigator 2.0 (push/pop) + Bottom NavigationBar |
| **Unique IDs** | `uuid` (v4) |
| **CSV Export** | `csv` package |
| **Backup/Share** | `share_plus`, `file_picker`, `path_provider` |
| **Date Formatting** | `intl` |
| **Equality Checks** | `equatable` |
| **UI Theme** | Material 3, Poppins font, custom light/dark themes |

---

## Project Architecture

This app strictly follows **Clean Architecture** with 3 layers per feature:

```
┌──────────────────────────────────────────────┐
│           PRESENTATION LAYER                 │
│   Pages (UI) + Providers (State)             │
├──────────────────────────────────────────────┤
│              DOMAIN LAYER                    │
│   Entities + Repositories (abstract)         │
│   + Use Cases (business logic)               │
├──────────────────────────────────────────────┤
│               DATA LAYER                     │
│   Models + Repository Impls + Data Sources   │
│   (SQLite via DatabaseHelper)                │
└──────────────────────────────────────────────┘
```

Each feature (`expense`, `budget`, `analytics`, `settings`, `home`) is an isolated module with its own domain, data, and presentation sub-layers. Dependency Injection (via `GetIt`) wires everything together at startup.

---

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── core/
│   ├── constants/
│   │   └── app_constants.dart         # App-wide constants (categories, currency, limits)
│   ├── database/
│   │   └── database_helper.dart       # SQLite setup, table creation, default data seeding
│   ├── di/
│   │   └── injection_container.dart   # GetIt dependency registration
│   ├── theme/
│   │   └── app_theme.dart             # Light & dark Material 3 themes
│   └── utils/
│       ├── currency_utils.dart        # Currency formatting utilities
│       └── enums/
│           └── view_status.dart       # ViewStatus enum (initial, loading, success, failure)
│
└── features/
    ├── home/
    │   └── presentation/
    │       └── pages/home_page.dart   # Bottom nav shell + Home overview dashboard
    │
    ├── expense/
    │   ├── data/
    │   │   ├── datasources/           # SQLite CRUD for transactions
    │   │   ├── models/                # TransactionModel (JSON serialization)
    │   │   └── repositories/          # TransactionRepositoryImpl
    │   ├── domain/
    │   │   ├── entities/              # TransactionEntity
    │   │   ├── repositories/          # TransactionRepository (abstract)
    │   │   └── usecases/              # AddTransaction, GetTransactions, UpdateTransaction, DeleteTransaction
    │   └── presentation/
    │       ├── pages/                 # AddExpensePage, ExpenseListPage (TransactionsPage)
    │       └── providers/             # ExpenseProvider
    │
    ├── budget/
    │   ├── data/ ...                  # BudgetModel, BudgetLocalDataSource, BudgetRepositoryImpl
    │   ├── domain/ ...                # BudgetEntity, BudgetRepository, Use Cases (CRUD)
    │   └── presentation/
    │       ├── pages/                 # BudgetPage, AddEditBudgetPage
    │       └── providers/             # BudgetProvider
    │
    ├── analytics/
    │   └── presentation/
    │       ├── pages/                 # AnalyticsPage (Pie + Bar charts)
    │       └── providers/             # AnalyticsProvider
    │
    └── settings/
        ├── data/
        │   └── datasources/           # BackupService (JSON), ExportService (CSV)
        └── presentation/
            ├── pages/                 # SettingsPage
            └── providers/             # SettingsProvider (theme toggle)
```

---

## Database Schema

The app uses a single **SQLite** database file (`expense_tracker.db`) with 4 tables:

### `transactions`
| Column | Type | Description |
|---|---|---|
| `id` | TEXT (PK) | UUID v4 |
| `amount` | REAL | Transaction amount |
| `category` | TEXT | Category name (e.g., "Food") |
| `type` | TEXT | `"expense"` or `"income"` |
| `date` | TEXT | ISO 8601 date string |
| `note` | TEXT | Optional note |
| `receipt` | TEXT | Optional receipt image path |
| `tags` | TEXT | JSON-encoded list of strings |
| `accountId` | TEXT | Linked account ID |
| `isRecurring` | INTEGER | 1 = recurring, 0 = one-time |
| `recurringInterval` | TEXT | e.g., `"monthly"` |
| `createdAt` | TEXT | ISO 8601 creation timestamp |

> **Indexes**: `idx_date`, `idx_category`, `idx_type` for fast queries.

### `budgets`
| Column | Type | Description |
|---|---|---|
| `id` | TEXT (PK) | UUID v4 |
| `category` | TEXT | Budget category |
| `limitAmount` | REAL | Maximum allowed spending |
| `period` | TEXT | `"weekly"`, `"monthly"`, `"yearly"` |
| `spent` | REAL | Auto-calculated from transactions |
| `startDate` | TEXT | Budget start date |
| `endDate` | TEXT | Budget end date |
| `alertThreshold` | REAL | Default 0.8 (80%) — triggers warning color |
| `createdAt` | TEXT | Creation timestamp |

### `categories`
| Column | Type | Description |
|---|---|---|
| `id` | TEXT (PK) | Lowercase name (e.g., "food") |
| `name` | TEXT | Display name |
| `icon` | TEXT | Emoji icon (e.g., 🍔) |
| `color` | TEXT | Hex color string |
| `isCustom` | INTEGER | 0 = default, 1 = user-created |
| `createdAt` | TEXT | Creation timestamp |

### `accounts`
| Column | Type | Description |
|---|---|---|
| `id` | TEXT (PK) | UUID or `"default"` |
| `name` | TEXT | Account name (e.g., "Cash") |
| `balance` | REAL | Current balance |
| `type` | TEXT | Account type (e.g., "cash") |
| `currency` | TEXT | Default: `"INR"` |
| `createdAt` | TEXT | Creation timestamp |

---

## How the App Works — Step by Step

### 1. App Startup & Initialization

When the app launches (`main.dart`), the following steps occur in order:

1. **Flutter binding** is initialized via `WidgetsFlutterBinding.ensureInitialized()`.
2. **Desktop SQLite FFI** is initialized if the platform is Windows or Linux using `sqfliteFfiInit()` and `databaseFactory = databaseFactoryFfi`.
3. **Dependency Injection** is set up by calling `initializeDependencies()`. This registers all services, repositories, use cases, and providers with `GetIt` in the correct order:
   - `DatabaseHelper` (singleton) — opens/creates the SQLite DB.
   - Data sources (`TransactionLocalDataSource`, `BudgetLocalDataSource`, `SettingsLocalDataSource`) — lazy singletons.
   - Repositories (`TransactionRepository`, `BudgetRepository`, `SettingsRepository`) — lazy singletons.
   - Use cases (`AddTransaction`, `GetTransactions`, etc.) — lazy singletons.
   - Providers (`ExpenseProvider`, `BudgetProvider`, `AnalyticsProvider`, `SettingsProvider`) — registered as factories (new instance per request).
4. **Database tables** are created on first launch (transactions, budgets, categories, accounts). Default categories (Food, Transport, Bills, etc.) and a default "Cash" account are seeded automatically.
5. **Orientation** is locked to portrait-up on Android/iOS.
6. `runApp()` starts the `ExpenseTrackerApp` widget.
7. `MultiProvider` wraps the app, providing `SettingsProvider`, `ExpenseProvider`, `BudgetProvider`, and `AnalyticsProvider` to the entire widget tree.
8. On startup, `ExpenseProvider.loadTransactions()` and `BudgetProvider.loadBudgets()` are called immediately to populate state.
9. The root widget `HomePage` is rendered.

---

### 2. Home Screen

The **Home Screen** (`home_page.dart`) is the main shell of the app. It contains:

- A **`NavigationBar`** at the bottom with 5 destinations:
  | Index | Tab | Page |
  |---|---|---|
  | 0 | 🏠 Home | `HomeOverviewPage` |
  | 1 | 🧾 Transactions | `TransactionsPage` |
  | 2 | 💼 Budget | `BudgetPage` |
  | 3 | 📈 Analytics | `AnalyticsPage` |
  | 4 | ⚙️ Settings | `SettingsPage` |

- A **FAB (Floating Action Button)** visible on tabs 0 and 1 that navigates to `AddExpensePage`.

The **Home Overview** section (`HomeOverviewPage`) displays:

1. **Balance Card** — A gradient purple card showing `totalIncome - totalExpense` as the total balance.
2. **Income & Expense Cards** — Two side-by-side cards showing total income (green) and total expense (red).
3. **Recent Transactions** — The last 5 transactions from `ExpenseProvider.transactions`, each with a category emoji icon, note, date, and color-coded amount. Tapping one navigates to the edit screen.
4. A **"See All"** button that switches the bottom nav to the Transactions tab.

All values are computed reactively using `Consumer<ExpenseProvider>` — any change to transaction data triggers automatic UI rebuild.

---

### 3. Adding a Transaction

Triggered by tapping the **FAB** or tapping an existing transaction in the list.

**`AddExpensePage`** flow:

1. **Type Selector** — A `SegmentedButton` lets the user choose between `Expense` (➖) or `Income` (➕).
2. **Amount Field** — Prefixed with `₹`, validated as a non-empty valid number.
3. **Category Dropdown** — Pulls from `AppConstants.defaultCategories` (Food, Transport, Entertainment, Bills, Shopping, Healthcare, Education, Salary, Business, Others).
4. **Note Field** — Optional multi-line text (max 3 lines).
5. **Date Picker** — Tap to pick a date via `showDatePicker`. Defaults to today.
6. **Submit Button**:
   - If **new transaction**: calls `ExpenseProvider.addNewTransaction()`, which:
     - Generates a UUID v4 ID.
     - Creates a `TransactionEntity`.
     - Calls the `AddTransaction` use case.
     - Use case calls `TransactionRepository.addTransaction()`.
     - Repository converts entity to `TransactionModel` and calls `TransactionLocalDataSource.addTransaction()`.
     - Data source executes `db.insert('transactions', ...)` with `ConflictAlgorithm.replace`.
     - After insert, calls `loadTransactions()` to refresh the in-memory list.
   - If **editing**: calls `ExpenseProvider.editTransaction()`, which follows the same path but calls `UPDATE` instead of `INSERT`.

After saving, the screen is popped and the home/transactions page reflects the updated data immediately.

---

### 4. Viewing All Transactions

**`TransactionsPage`** (Transactions tab) displays the full transaction list:

- Uses `Consumer<ExpenseProvider>` to listen to the transactions list.
- Shows a `ListView.builder` of `Dismissible` + `Card` widgets.
- Each card shows:
  - A colored circular avatar (red for expense, green for income)
  - Category name
  - Note or formatted date
  - Color-coded amount (- for expense, + for income)
- **Swipe left** on any item triggers `provider.removeTransaction(id)`, which:
  - Calls `DeleteTransaction` use case → `TransactionRepository.deleteTransaction()` → `db.delete(...)`.
  - Refreshes the list.
- **Tap** on any item navigates to `AddExpensePage` in edit mode, passing the existing `TransactionEntity`.

---

### 5. Managing Budgets

**`BudgetPage`** (Budget tab) allows users to set and track spending limits per category:

**Viewing Budgets:**
- Lists all budgets from `BudgetProvider.budgets`.
- Each card shows:
  - Category name + period (WEEKLY / MONTHLY / YEARLY)
  - A `LinearProgressIndicator` showing `spent / limitAmount`
  - Color logic:
    - 🟢 Green: spending is under the alert threshold (default 80%)
    - 🟠 Orange: spending is between 80% and 100% of the limit (alert zone)
    - 🔴 Red: spending exceeds the limit
  - Spent amount vs. limit amount in text
  - Edit ✏️ and Delete 🗑️ icon buttons

**Adding/Editing a Budget (`AddEditBudgetPage`):**
1. **Category Dropdown** — Pick from the default category list.
2. **Limit Amount** — Enter the maximum spending limit for the period.
3. **Period Dropdown** — Choose `Weekly`, `Monthly`, or `Yearly`. Selecting a period auto-adjusts the end date.
4. **Start/End Date Pickers** — Tap tiles to open date pickers.
5. **Save** — Calls `BudgetProvider.addBudget()` or `updateBudget()`, which:
   - Calls the respective use case → repository → `db.insert/update('budgets', ...)`.
   - The `spent` value is **dynamically calculated** by querying the `transactions` table for matching category and date range (`SUM(amount)` query) every time budgets are loaded — ensuring always-accurate real-time budget tracking.

---

### 6. Analytics & Reports

**`AnalyticsPage`** provides visual financial insights with a date-range filter.

**Date Range Selection:**
- Default range is the last 30 days.
- Tap the calendar icon in the app bar to open `showDateRangePicker` and change the range.
- Changing the date range calls `AnalyticsProvider.loadAnalyticsData(start, end)`.

**Data Loading:**
1. `AnalyticsProvider` fetches all transactions in the selected range via `TransactionRepository.getTransactionsByDateRange()`.
2. It processes the data:
   - Filters only `type == 'expense'` transactions.
   - Builds `categoryBreakdown: Map<String, double>` — total spent per category.
   - Builds `dailyTrend: Map<DateTime, double>` — total spent per day.
   - Computes `totalExpense`.

**Tab 1 — Overview (Pie Chart):**
- Renders a `PieChart` (from `fl_chart`) with one slice per category.
- Each slice shows the percentage of total expense.
- Below the chart, a legend lists each category with its total amount and percentage.

**Tab 2 — Trends (Bar Chart):**
- Renders a `BarChart` (from `fl_chart`) with one bar per day in the selected range.
- X-axis shows dates; Y-axis shows spending amount.
- Tapping a bar shows a tooltip with the exact date and amount.
- Bars are sorted chronologically and intelligently skip labels when the range is wide.

---

### 7. Settings & Data Management

**`SettingsPage`** provides app configuration and data management options:

**Dark Mode Toggle:**
- A `SwitchListTile` calls `SettingsProvider.toggleTheme()`.
- Switches between `ThemeMode.light` and `ThemeMode.dark`.
- `SettingsProvider` notifies listeners; `Consumer<SettingsProvider>` at the root `MaterialApp` level re-renders the app with the new theme.

**Back Up Data:**
- Calls `ExpenseProvider.exportData()`, which uses `BackupService.createBackup()`.
- Serializes all `TransactionEntity` objects to a JSON array.
- Writes to `{appDocumentsDir}/backup_transactions.json`.
- Shows a snackbar with the file path on success.

**Import Data:**
- Opens a file picker (`FilePicker.platform.pickFiles`) filtered to `.json` files.
- Calls `ExpenseProvider.importData(path)`.
- `BackupService.parseBackup()` reads and deserializes the JSON file back to `TransactionModel` list.
- Each transaction is inserted into the database via the `AddTransaction` use case. Since the repository uses `ConflictAlgorithm.replace`, existing records with the same ID are safely overwritten.
- Calls `loadTransactions()` to refresh the UI.

**Export to CSV (Excel):**
- Calls `ExpenseProvider.exportToCsv()`, which uses `ExportService.generateCsv()`.
- Builds a 2D list with headers `[Date, Type, Category, Amount, Note, Account]`.
- Converts to CSV string using `ListToCsvConverter`.
- Writes to `{appDocumentsDir}/transactions_export.csv`.
- Shows a snackbar with the file path on success.

---

## State Management Flow

The app uses **Provider** (`ChangeNotifier`) for reactive state management. Here is the data flow for a typical action:

```
User Action (UI)
      │
      ▼
  Provider Method
  (e.g., ExpenseProvider.addNewTransaction)
      │
      ▼
   Use Case
  (e.g., AddTransaction.call)
      │
      ▼
  Repository (abstract interface)
  (TransactionRepository.addTransaction)
      │
      ▼
  Repository Implementation
  (TransactionRepositoryImpl)
      │
      ▼
  Local Data Source
  (TransactionLocalDataSourceImpl)
      │
      ▼
  SQLite Database
  (DatabaseHelper → sqflite → expense_tracker.db)
      │
      ▼
  Provider reloads state & calls notifyListeners()
      │
      ▼
  Consumer<Provider> rebuilds UI widgets
```

`ViewStatus` enum (`initial`, `loading`, `success`, `failure`) is used across providers to control UI states (loading spinner, error messages, data display).

---

## Getting Started

### Prerequisites

- Flutter SDK `^3.8.1`
- Dart SDK `^3.8.1`
- For Windows/Linux: SQLite FFI support (handled automatically via `sqflite_common_ffi`)

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/your-username/expense_tracker_pro.git
cd expense_tracker_pro

# 2. Install dependencies
flutter pub get

# 3. Run on your target platform
flutter run                          # Default connected device
flutter run -d windows               # Windows desktop
flutter run -d linux                 # Linux desktop
flutter run -d android               # Android device/emulator
flutter run -d ios                   # iOS simulator/device

# 4. Build for release
flutter build apk --release          # Android APK
flutter build windows --release      # Windows executable
```

### First Launch

On the very first run, the app automatically:
- Creates the SQLite database at the platform's default database path.
- Seeds 10 default categories (Food, Transport, Entertainment, Bills, Shopping, Healthcare, Education, Salary, Business, Others).
- Creates a default "Cash" account.

No account creation, sign-in, or internet connection is required.

---

## Dependencies

```yaml
# Core
provider: ^6.1.1          # State management
get_it: ^7.6.4             # Dependency injection

# Database
sqflite: ^2.3.0            # SQLite for mobile
sqflite_common_ffi: ^2.3.0+4  # SQLite for Windows/Linux

# Charts
fl_chart: ^0.65.0          # Pie & bar charts

# Utilities
intl: ^0.18.1              # Date & currency formatting
uuid: ^4.2.1               # UUID v4 ID generation
equatable: ^2.0.5          # Value equality

# File & IO
path_provider: ^2.1.1      # App documents directory
path: ^1.8.3               # File path utilities
file_picker: ^10.3.10      # JSON import file picker
csv: ^5.1.1                # CSV export

# Sharing
share_plus: ^7.2.1         # File sharing

# Image
image_picker: ^1.0.4       # Receipt image picking

# Security (available, not yet wired in UI)
local_auth: ^2.1.7         # Biometric authentication
encrypt: ^5.0.3            # Data encryption

# Notifications (available, not yet wired in UI)
flutter_local_notifications: ^16.2.0

# PDF (available, not yet wired in UI)
pdf: ^3.10.7
printing: ^5.11.1
```

---

## Platform Support

| Platform | Status | Notes |
|---|---|---|
| ✅ Android | Supported | Portrait-locked, sqflite native |
| ✅ iOS | Supported | Portrait-locked, sqflite native |
| ✅ Windows | Supported | `sqflite_common_ffi` for SQLite FFI |
| ✅ Linux | Supported | `sqflite_common_ffi` for SQLite FFI |
| 🔲 macOS | Not tested | May work with FFI setup |
| 🔲 Web | Not supported | SQLite not available on web |

---

## Default Categories

| Category | Icon | Color |
|---|---|---|
| Food | 🍔 | Green |
| Transport | 🚗 | Blue |
| Entertainment | 🎬 | Pink |
| Bills | 📱 | Orange |
| Shopping | 🛍️ | Purple |
| Healthcare | ⚕️ | Red |
| Education | 📚 | Indigo |
| Salary | 💰 | Green |
| Business | 💼 | Blue Grey |
| Others | 📦 | Grey |

---

## App Version

- **Version**: 1.0.0+1
- **Flutter SDK**: `^3.8.1`
- **Architecture**: Clean Architecture (Domain / Data / Presentation)
- **Currency Default**: INR (₹)

---

*Built with ❤️ using Flutter & Clean Architecture.*
