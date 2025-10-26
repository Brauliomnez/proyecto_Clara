import express from 'express';
import Sale from '../models/Sale.js';
import Product from '../models/Product.js';

const router = express.Router();

// Create new sale
router.post('/', async (req, res) => {
  try {
    const sale = new Sale(req.body);
    
    // Update product stock
    for (const item of sale.items) {
      await Product.findByIdAndUpdate(
        item.product,
        { $inc: { stock: -item.quantity } }
      );
    }
    
    await sale.save();
    await sale.populate('items.product', 'name price');
    res.status(201).json(sale);
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

// Get all sales
router.get('/', async (req, res) => {
  try {
    const { startDate, endDate, limit = 50 } = req.query;
    let query = {};
    
    if (startDate || endDate) {
      query.createdAt = {};
      if (startDate) query.createdAt.$gte = new Date(startDate);
      if (endDate) query.createdAt.$lte = new Date(endDate);
    }
    
    const sales = await Sale.find(query)
      .populate('items.product', 'name price')
      .sort({ createdAt: -1 })
      .limit(parseInt(limit));
    
    res.json(sales);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get sales summary
router.get('/summary', async (req, res) => {
  try {
    const { startDate, endDate } = req.query;
    let matchQuery = {};
    
    if (startDate || endDate) {
      matchQuery.createdAt = {};
      if (startDate) matchQuery.createdAt.$gte = new Date(startDate);
      if (endDate) matchQuery.createdAt.$lte = new Date(endDate);
    }
    
    const summary = await Sale.aggregate([
      { $match: matchQuery },
      {
        $group: {
          _id: null,
          totalSales: { $sum: '$finalAmount' },
          totalTransactions: { $sum: 1 },
          averageSale: { $avg: '$finalAmount' }
        }
      }
    ]);
    
    res.json(summary[0] || { totalSales: 0, totalTransactions: 0, averageSale: 0 });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get daily sales
router.get('/daily', async (req, res) => {
  try {
    const { date } = req.query;
    const targetDate = date ? new Date(date) : new Date();
    const startOfDay = new Date(targetDate.setHours(0, 0, 0, 0));
    const endOfDay = new Date(targetDate.setHours(23, 59, 59, 999));
    
    const dailySales = await Sale.find({
      createdAt: { $gte: startOfDay, $lte: endOfDay }
    }).populate('items.product', 'name price');
    
    const totalAmount = dailySales.reduce((sum, sale) => sum + sale.finalAmount, 0);
    
    res.json({
      date: startOfDay,
      sales: dailySales,
      totalAmount,
      transactionCount: dailySales.length
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

export default router;
