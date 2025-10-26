# POS Frontend - Flutter

Frontend application for Point of Sale system built with Flutter.

## Features

- **Dashboard**: Product inventory management with visual cards
- **Analytics**: Daily utility, sales indicators, and cash flow analysis
- **Product Management**: Add, edit, delete products with real-time updates
- **Low Stock Alerts**: Visual indicators for low stock items
- **Responsive Design**: Clean, modern UI matching the provided design

## Screenshots

The app includes:
- Main dashboard with product cards
- Summary cards showing total products and inventory value
- Low stock alerts
- Analytics screen with daily utility and indicators
- Add/Edit product dialogs

## Setup

1. **Prerequisites**:
   - Flutter SDK (3.0.0 or higher)
   - Dart SDK
   - Android Studio / VS Code with Flutter extensions

2. **Install dependencies**:
   ```bash
   cd pos_frontend
   flutter pub get
   ```

3. **Run the app**:
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart                 # App entry point with navigation
├── models/
│   └── product.dart         # Product data model
├── services/
│   ├── api_service.dart     # Backend API integration
│   └── analytics_service.dart # Analytics data service
├── screens/
│   ├── dashboard_screen.dart # Main dashboard
│   └── analytics_screen.dart # Analytics and indicators
└── widgets/
    ├── summary_card.dart     # Summary metrics cards
    ├── product_card.dart     # Product display cards
    └── add_product_dialog.dart # Product add/edit dialog
```

## API Integration

The app connects to the Node.js backend at `http://localhost:3000/api`:

- **Inventory**: `/api/inventory` - Product CRUD operations
- **Analytics**: `/api/analytics/*` - Daily utility and indicators
- **Real-time updates**: Automatic refresh after operations

## Key Features

### Dashboard
- Visual product cards with category icons
- Low stock indicators
- Search functionality
- Add/Edit/Delete products
- Real-time inventory updates

### Analytics
- Daily utility calculations
- Sales and purchase indicators
- Cash flow analysis
- Inventory value summary

### Product Management
- Form validation
- Category-based icons and colors
- Stock level tracking
- Profit per unit calculations

## Dependencies

- `flutter`: SDK
- `provider`: State management
- `http`: API communication
- `cupertino_icons`: iOS-style icons

## Backend Requirements

Make sure the Node.js backend is running on `http://localhost:3000` before starting the Flutter app.
