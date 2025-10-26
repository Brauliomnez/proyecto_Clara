import express from 'express';
import Sale from '../models/Sale.js';
import Purchase from '../models/Purchase.js';
import Product from '../models/Product.js';

const router = express.Router();

// Get daily utility/profit
router.get('/daily-utility', async (req, res) => {
  try {
    const { date } = req.query;
    const targetDate = date ? new Date(date) : new Date();
    const startOfDay = new Date(targetDate.setHours(0, 0, 0, 0));
    const endOfDay = new Date(targetDate.setHours(23, 59, 59, 999));
    
    // Get sales for the day
    const sales = await Sale.find({
      createdAt: { $gte: startOfDay, $lte: endOfDay }
    }).populate('items.product', 'name cost price');
    
    // Calculate total revenue and cost
    let totalRevenue = 0;
    let totalCost = 0;
    
    sales.forEach(sale => {
      sale.items.forEach(item => {
        totalRevenue += item.totalPrice;
        totalCost += item.quantity * item.product.cost;
      });
    });
    
    const profit = totalRevenue - totalCost;
    const profitMargin = totalRevenue > 0 ? (profit / totalRevenue) * 100 : 0;
    
    res.json({
      date: startOfDay,
      totalRevenue,
      totalCost,
      profit,
      profitMargin: Math.round(profitMargin * 100) / 100,
      transactionCount: sales.length
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get indicators (sales, purchases, cash flow)
router.get('/indicators', async (req, res) => {
  try {
    const { period = '7' } = req.query; // days
    const endDate = new Date();
    const startDate = new Date();
    startDate.setDate(startDate.getDate() - parseInt(period));
    
    // Sales data
    const sales = await Sale.find({
      createdAt: { $gte: startDate, $lte: endDate }
    });
    
    const totalSales = sales.reduce((sum, sale) => sum + sale.finalAmount, 0);
    const salesCount = sales.length;
    
    // Purchases data
    const purchases = await Purchase.find({
      createdAt: { $gte: startDate, $lte: endDate }
    });
    
    const totalPurchases = purchases.reduce((sum, purchase) => sum + purchase.totalAmount, 0);
    const purchasesCount = purchases.length;
    
    // Cash flow
    const cashFlow = totalSales - totalPurchases;
    
    // Daily averages
    const days = parseInt(period);
    const avgDailySales = totalSales / days;
    const avgDailyPurchases = totalPurchases / days;
    const avgDailyCashFlow = cashFlow / days;
    
    res.json({
      period: `${period} days`,
      startDate,
      endDate,
      sales: {
        total: totalSales,
        count: salesCount,
        dailyAverage: Math.round(avgDailySales * 100) / 100
      },
      purchases: {
        total: totalPurchases,
        count: purchasesCount,
        dailyAverage: Math.round(avgDailyPurchases * 100) / 100
      },
      cashFlow: {
        total: cashFlow,
        dailyAverage: Math.round(avgDailyCashFlow * 100) / 100
      }
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get inventory value
router.get('/inventory-value', async (req, res) => {
  try {
    const products = await Product.find({ isActive: true });
    
    const totalValue = products.reduce((sum, product) => {
      return sum + (product.stock * product.cost);
    }, 0);
    
    const lowStockCount = products.filter(product => product.isLowStock).length;
    
    res.json({
      totalValue,
      totalProducts: products.length,
      lowStockCount,
      averageValue: products.length > 0 ? totalValue / products.length : 0
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get top selling products
router.get('/top-products', async (req, res) => {
  try {
    const { limit = 10, period = '30' } = req.query;
    const endDate = new Date();
    const startDate = new Date();
    startDate.setDate(startDate.getDate() - parseInt(period));
    
    const topProducts = await Sale.aggregate([
      {
        $match: {
          createdAt: { $gte: startDate, $lte: endDate }
        }
      },
      { $unwind: '$items' },
      {
        $group: {
          _id: '$items.product',
          totalQuantity: { $sum: '$items.quantity' },
          totalRevenue: { $sum: '$items.totalPrice' }
        }
      },
      {
        $lookup: {
          from: 'products',
          localField: '_id',
          foreignField: '_id',
          as: 'product'
        }
      },
      { $unwind: '$product' },
      {
        $project: {
          productName: '$product.name',
          totalQuantity: 1,
          totalRevenue: 1,
          averagePrice: { $divide: ['$totalRevenue', '$totalQuantity'] }
        }
      },
      { $sort: { totalQuantity: -1 } },
      { $limit: parseInt(limit) }
    ]);
    
    res.json(topProducts);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

export default router;
