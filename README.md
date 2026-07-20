# JVentory — POS & Inventory Management System

A cross-platform **Point-of-Sale (POS) and Inventory Management** application built with **Flutter** and powered by **Firebase**. JVentory provides a streamlined solution for managing products, processing orders, tracking inventory, handling clients, and viewing business analytics — all from a single, role-based interface.

---

## Features

### Authentication & Role-Based Access
- Secure email/password authentication via **Firebase Auth**
- Two distinct user roles with tailored dashboards:
  - **Owner** — Full system access including POS, orders, inventory, analytics, user & client management
  - **Warehouse** — Focused access to inventory management, stock adjustments, and order viewing
- Active/Inactive user status enforcement (inactive accounts are blocked at login)

### Point of Sale (POS)
- Create and process sales orders directly from the app
- Support for both **bulk** (case, sack, bag, box) and **piece** selling modes
- Automatic price calculation with subtotals and order totals
- Client selection with address auto-fill
- Real-time stock validation and reservation

### Inventory Management
- Full product catalog with categories: **Food**, **Beverage**, **Utilities**
- Bulk unit tracking (case, sack, bag, box) with configurable pieces-per-unit
- Real-time stock status indicators: **OK**, **Low**, **Over-Allocated**
- Configurable reorder levels with low-stock alerts
- Stock adjustment functionality for warehouse staff

### Order Management
- Complete order lifecycle tracking with delivery statuses:
  - `Processing` → `In Transit` → `Delivered` / `Failed`
- Order source tracking (Manager vs. Warehouse)
- Detailed order items with product name, quantity, unit price, and subtotal
- Order notes support

### Analytics Dashboard
- **Revenue summary** — Total revenue from delivered orders
- **Sales trends** — Filterable by Day, Week, Month, and Year with interactive charts (powered by `fl_chart`)
- **Top products** — Top 5 products ranked by revenue
- **Inventory overview** — Real-time product stock levels
- **Low stock alerts** — Automatic detection of products below reorder threshold

### User Management (Owner Only)
- Create, edit, and manage system users
- Assign roles (Owner / Warehouse) and toggle active/inactive status

### Client Management (Owner Only)
- Maintain a client directory with names and addresses
- Link clients to orders for streamlined POS checkout

### Responsive Design
- Adaptive layout supporting both **portrait** and **landscape** orientations
- `NavigationBar` in portrait mode, `NavigationRail` in landscape mode
- Custom theming with gradient backgrounds and Google Fonts

---

## Architecture

The project follows a clean, layered architecture:

```
lib/
├── main.dart                   # App entry point & route gating
├── firebase_options.dart       # Firebase configuration (auto-generated)
│
├── models/                     # Data models (Firestore ↔ Dart)
│   ├── client_model.dart       # Client entity
│   ├── order_model.dart        # Order & OrderItem entities
│   ├── product_model.dart      # Product entity with stock logic
│   └── user_model.dart         # User entity with role/status enums
│
├── providers/                  # State management (Provider)
│   └── auth_provider.dart      # Authentication state
│
├── services/                   # Firebase business logic
│   ├── analytics_service.dart  # Revenue, trends, top products, alerts
│   ├── auth_service.dart       # Firebase Auth wrapper
│   ├── client_service.dart     # Client CRUD operations
│   ├── order_service.dart      # Order CRUD & status transitions
│   ├── product_service.dart    # Product CRUD operations
│   └── user_service.dart       # User CRUD operations
│
├── screens/                    # UI screens
│   ├── login_screen.dart       # Login page
│   ├── owner/                  # Owner-specific screens
│   │   ├── owner_home.dart             # Owner dashboard shell
│   │   ├── pos_screen.dart             # Point-of-Sale interface
│   │   ├── orders_screen.dart          # Order listing & management
│   │   ├── product_list_screen.dart    # Product catalog
│   │   ├── add_edit_product_screen.dart # Product form
│   │   ├── analytics_screen.dart       # Analytics dashboard
│   │   ├── user_list_screen.dart       # User management
│   │   ├── add_edit_user_screen.dart    # User form
│   │   ├── client_list_screen.dart     # Client directory
│   │   └── add_edit_client_screen.dart  # Client form
│   └── warehouse/              # Warehouse-specific screens
│       ├── warehouse_home.dart         # Warehouse dashboard shell
│       ├── inventory_screen.dart       # Stock overview
│       ├── adjust_stock_screen.dart    # Stock adjustments
│       └── orders_screen.dart          # Order viewing
│
└── widgets/                    # Reusable UI components
    ├── app_theme.dart          # Theme, colors, gradients
    ├── order_tile.dart         # Order list item widget
    ├── product_card.dart       # Product display card
    └── status_badge.dart       # Delivery status badge
```

---

## Tech Stack

| Layer              | Technology                                                    |
| ------------------ | ------------------------------------------------------------- |
| **Framework**      | Flutter (Dart SDK ^3.12.2)                                    |
| **Backend**        | Firebase (Auth, Cloud Firestore)                              |
| **State Mgmt**     | Provider                                                      |
| **Charts**         | fl_chart                                                      |
| **Typography**     | Google Fonts                                                  |
| **Animations**     | Flutter SpinKit                                               |
| **Date Formatting**| intl                                                          |
| **Platforms**      | Android, iOS, Web, Windows, macOS, Linux                      |

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (^3.12.2)
- A Firebase project with **Authentication** and **Cloud Firestore** enabled
- [FlutterFire CLI](https://firebase.flutter.dev/docs/cli/) (recommended for Firebase setup)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd jvictor
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**

   The project already includes a `firebase_options.dart` file. If you need to reconfigure for your own Firebase project:
   ```bash
   flutterfire configure
   ```

4. **Set up Firestore collections**

   Create the following collections in your Firestore database:

   | Collection   | Description                          |
   | ------------ | ------------------------------------ |
   | `users`      | User profiles with role and status   |
   | `products`   | Product catalog with stock data      |
   | `orders`     | Sales orders with line items         |
   | `clients`    | Client directory                     |

5. **Create an initial Owner user**

   - Create a user in Firebase Authentication (Email/Password)
   - Add a corresponding document in the `users` collection with:
     ```json
     {
       "name": "Your Name",
       "email": "your@email.com",
       "role": "owner",
       "status": "active"
     }
     ```

6. **Run the app**
   ```bash
   flutter run
   ```

---

## Firestore Data Models

### `users`
| Field    | Type   | Values                  |
| -------- | ------ | ----------------------- |
| `name`   | string |                         |
| `email`  | string |                         |
| `role`   | string | `owner` \| `warehouse`  |
| `status` | string | `active` \| `inactive`  |

### `products`
| Field             | Type   | Values                                   |
| ----------------- | ------ | ---------------------------------------- |
| `name`            | string |                                          |
| `category`        | string | `food` \| `beverage` \| `utilities`      |
| `bulk_unit`       | string | `case` \| `sack` \| `bag` \| `box`      |
| `pieces_per_unit` | number |                                          |
| `bulk_price`      | number |                                          |
| `piece_price`     | number |                                          |
| `pieces_on_hand`  | number |                                          |
| `reserved`        | number |                                          |
| `reorder_level`   | number |                                          |

### `orders`
| Field              | Type      | Values                                              |
| ------------------ | --------- | --------------------------------------------------- |
| `client_id`        | string    |                                                     |
| `client_name`      | string    |                                                     |
| `client_address`   | string    |                                                     |
| `source`           | string    | `manager` \| `warehouse`                            |
| `notes`            | string    |                                                     |
| `items`            | array     | Array of `OrderItem` maps                           |
| `total`            | number    |                                                     |
| `created_at`       | timestamp |                                                     |
| `delivery_status`  | string    | `processing` \| `in_transit` \| `delivered` \| `failed` |

### `clients`
| Field     | Type   |
| --------- | ------ |
| `name`    | string |
| `address` | string |

---

## License

This project is developed as a **Summer Term Project**.
