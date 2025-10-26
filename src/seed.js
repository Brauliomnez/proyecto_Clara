import mongoose from 'mongoose';
import Product from './models/Product.js';
import Sale from './models/Sale.js';
import Purchase from './models/Purchase.js';

// Connect to MongoDB
mongoose.connect('mongodb+srv://Adminclara:4adminclara.@cluster0.c8vypqa.mongodb.net/?appName=Cluster0')
  .then(() => console.log('Connected to MongoDB'))
  .catch(err => console.error('MongoDB connection error:', err));

// Sample data
const sampleProducts = [
  {
    name: 'Coffee Mug',
    category: 'Kitchen',
    price: 15.99,
    cost: 8.50,
    stock: 25,
    minStock: 5,
    description: 'Ceramic coffee mug with company logo'
  },
  {
    name: 'Notebook',
    category: 'Office',
    price: 12.99,
    cost: 6.00,
    stock: 3,
    minStock: 5,
    description: 'Spiral bound notebook, 200 pages'
  },
  {
    name: 'Sandwich',
    category: 'Food',
    price: 7.50,
    cost: 3.00,
    stock: 15,
    minStock: 10,
    description: 'Fresh deli sandwich'
  }
];

async function seedDatabase() {
  try {
    // Clear existing data
    await Product.deleteMany({});
    await Sale.deleteMany({});
    await Purchase.deleteMany({});
    
    console.log('Cleared existing data');
    
    // Create products
    const products = await Product.insertMany(sampleProducts);
    console.log(`Created ${products.length} products`);
    
    // Create sample sales
    const sampleSales = [
      {
        items: [
          {
            product: products[0]._id,
            quantity: 2,
            unitPrice: 15.99,
            totalPrice: 31.98
          }
        ],
        totalAmount: 31.98,
        discount: 0,
        finalAmount: 31.98,
        paymentMethod: 'cash',
        customer: 'John Doe'
      },
      {
        items: [
          {
            product: products[1]._id,
            quantity: 1,
            unitPrice: 12.99,
            totalPrice: 12.99
          },
          {
            product: products[2]._id,
            quantity: 2,
            unitPrice: 7.50,
            totalPrice: 15.00
          }
        ],
        totalAmount: 27.99,
        discount: 2.00,
        finalAmount: 25.99,
        paymentMethod: 'card',
        customer: 'Jane Smith'
      }
    ];
    
    const sales = await Sale.insertMany(sampleSales);
    console.log(`Created ${sales.length} sales`);
    
    // Create sample purchase
    const samplePurchase = {
      items: [
        {
          product: products[0]._id,
          quantity: 10,
          unitCost: 8.50,
          totalCost: 85.00
        }
      ],
      totalAmount: 85.00,
      supplier: 'Wholesale Supplier',
      invoiceNumber: 'INV-001',
      paymentMethod: 'credit',
      notes: 'Monthly restock order'
    };
    
    const purchase = await Purchase.create(samplePurchase);
    console.log('Created 1 purchase');
    
    console.log('Database seeded successfully!');
    process.exit(0);
  } catch (error) {
    console.error('Error seeding database:', error);
    process.exit(1);
  }
}

seedDatabase();
