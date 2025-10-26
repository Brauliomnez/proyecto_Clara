# POS Backend API

Backend API for Point of Sale (POS) application with inventory management, sales tracking, and analytics.

## Features

- **Inventory Management**: CRUD operations for products, stock tracking, low stock alerts
- **Sales Management**: Process sales, track transactions, daily sales reports
- **Analytics**: Daily utility calculations, sales/purchases indicators, cash flow analysis
- **Cost Calculator**: Profit margin calculations, pricing tools, bulk calculations

## Setup

1. Install dependencies:
```bash
npm install
```

2. Set environment variables (create .env file):
```
MONGODB_URI=mongodb+srv://Adminclara:4adminclara.@cluster0.c8vypqa.mongodb.net/?appName=Cluster0
PORT=3000
NODE_ENV=development
```

3. Start the server:
```bash
# Development
npm run dev

# Production
npm start
```

## API Endpoints

### Inventory (`/api/inventory`)
- `GET /` - Get all products with inventory summary
- `GET /:id` - Get single product
- `POST /` - Create new product
- `PUT /:id` - Update product
- `PATCH /:id/stock` - Update stock quantity
- `DELETE /:id` - Deactivate product
- `GET /alerts/low-stock` - Get low stock products

### Sales (`/api/sales`)
- `POST /` - Create new sale
- `GET /` - Get all sales (with date filters)
- `GET /summary` - Get sales summary
- `GET /daily` - Get daily sales

### Analytics (`/api/analytics`)
- `GET /daily-utility` - Calculate daily profit/utility
- `GET /indicators` - Get sales/purchases/cash flow indicators
- `GET /inventory-value` - Get total inventory value
- `GET /top-products` - Get top selling products

### Calculator (`/api/calculator`)
- `POST /profit-margin` - Calculate profit margin
- `POST /selling-price` - Calculate selling price from cost and margin
- `POST /cost-from-price` - Calculate cost from price and margin
- `POST /bulk-calculation` - Bulk cost calculations
- `GET /product-profitability/:id` - Get product profitability analysis

## Database Models

- **Product**: Inventory items with cost, price, stock tracking
- **Sale**: Sales transactions with items and totals
- **Purchase**: Purchase transactions for inventory restocking

## Example Usage

### Create a product:
```bash
curl -X POST http://localhost:3000/api/inventory \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Coffee Mug",
    "category": "Kitchen",
    "price": 15.99,
    "cost": 8.50,
    "stock": 25,
    "minStock": 5
  }'
```

### Create a sale:
```bash
curl -X POST http://localhost:3000/api/sales \
  -H "Content-Type: application/json" \
  -d '{
    "items": [{
      "product": "PRODUCT_ID",
      "quantity": 2,
      "unitPrice": 15.99,
      "totalPrice": 31.98
    }],
    "totalAmount": 31.98,
    "discount": 0,
    "paymentMethod": "cash"
  }'
```

### Get daily utility:
```bash
curl http://localhost:3000/api/analytics/daily-utility?date=2024-01-15
```
