import express from 'express';
import Product from '../models/Product.js';

const router = express.Router();

// Calculate profit margin
router.post('/profit-margin', async (req, res) => {
  try {
    const { cost, price } = req.body;
    
    if (!cost || !price || cost < 0 || price < 0) {
      return res.status(400).json({ error: 'Cost and price must be positive numbers' });
    }
    
    const profit = price - cost;
    const profitMargin = (profit / price) * 100;
    const markup = (profit / cost) * 100;
    
    res.json({
      cost,
      price,
      profit,
      profitMargin: Math.round(profitMargin * 100) / 100,
      markup: Math.round(markup * 100) / 100
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Calculate selling price from cost and desired margin
router.post('/selling-price', async (req, res) => {
  try {
    const { cost, profitMargin } = req.body;
    
    if (!cost || profitMargin === undefined || cost < 0 || profitMargin < 0) {
      return res.status(400).json({ error: 'Cost and profit margin must be positive numbers' });
    }
    
    const sellingPrice = cost / (1 - (profitMargin / 100));
    const profit = sellingPrice - cost;
    
    res.json({
      cost,
      profitMargin,
      sellingPrice: Math.round(sellingPrice * 100) / 100,
      profit: Math.round(profit * 100) / 100
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Calculate cost from selling price and margin
router.post('/cost-from-price', async (req, res) => {
  try {
    const { price, profitMargin } = req.body;
    
    if (!price || profitMargin === undefined || price < 0 || profitMargin < 0) {
      return res.status(400).json({ error: 'Price and profit margin must be positive numbers' });
    }
    
    const cost = price * (1 - (profitMargin / 100));
    const profit = price - cost;
    
    res.json({
      price,
      profitMargin,
      cost: Math.round(cost * 100) / 100,
      profit: Math.round(profit * 100) / 100
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Bulk cost calculation for products
router.post('/bulk-calculation', async (req, res) => {
  try {
    const { products } = req.body;
    
    if (!Array.isArray(products)) {
      return res.status(400).json({ error: 'Products must be an array' });
    }
    
    const results = products.map(product => {
      const { cost, price, profitMargin } = product;
      
      if (cost && price) {
        const profit = price - cost;
        const calculatedMargin = (profit / price) * 100;
        return {
          ...product,
          profit,
          profitMargin: Math.round(calculatedMargin * 100) / 100
        };
      } else if (cost && profitMargin !== undefined) {
        const sellingPrice = cost / (1 - (profitMargin / 100));
        const profit = sellingPrice - cost;
        return {
          ...product,
          price: Math.round(sellingPrice * 100) / 100,
          profit: Math.round(profit * 100) / 100,
          profitMargin
        };
      } else if (price && profitMargin !== undefined) {
        const calculatedCost = price * (1 - (profitMargin / 100));
        const profit = price - calculatedCost;
        return {
          ...product,
          cost: Math.round(calculatedCost * 100) / 100,
          profit: Math.round(profit * 100) / 100,
          profitMargin
        };
      } else {
        return { ...product, error: 'Insufficient data for calculation' };
      }
    });
    
    res.json({ results });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get product profitability analysis
router.get('/product-profitability/:id', async (req, res) => {
  try {
    const product = await Product.findById(req.params.id);
    
    if (!product) {
      return res.status(404).json({ error: 'Product not found' });
    }
    
    const profitPerUnit = product.profitPerUnit;
    const profitMargin = (profitPerUnit / product.price) * 100;
    const markup = (profitPerUnit / product.cost) * 100;
    const totalProfit = profitPerUnit * product.stock;
    
    res.json({
      product: {
        name: product.name,
        cost: product.cost,
        price: product.price,
        stock: product.stock
      },
      profitability: {
        profitPerUnit,
        profitMargin: Math.round(profitMargin * 100) / 100,
        markup: Math.round(markup * 100) / 100,
        totalProfit: Math.round(totalProfit * 100) / 100
      }
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

export default router;
