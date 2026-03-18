const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
require('dotenv').config();

const app = express();

const Order = require('./models/Order');

// Middleware
app.use(express.json());
app.use(cors());

const productRoute = require('./routes/product');
app.use('/api/products', productRoute);

// Kết nối MongoDB
mongoose.connect(process.env.MONGO_URI)
  .then(() => console.log('✅ Đã kết nối thành công với MongoDB!'))
  .catch((err) => console.error('❌ Lỗi kết nối MongoDB:', err));

// API Test
app.get('/api', (req, res) => {
  res.json({ message: "Chào mừng đến với API bán giày Nike!" });
});

// Chạy server
const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
  console.log(`🚀 Server backend đang chạy tại port ${PORT}`);
});

// API Tạo đơn hàng mới
app.post('/api/orders', async (req, res) => {
  try {
    // Lấy dữ liệu từ App Flutter gửi lên
    const { customerName, phone, address, totalAmount, items } = req.body;

    // Tạo một đơn hàng mới bằng Mongoose
    const newOrder = new Order({
      customerName,
      phone,
      address,
      totalAmount,
      items
    });

    // Lưu vào MongoDB
    const savedOrder = await newOrder.save();

    // Phản hồi lại cho App Flutter biết là đã thành công
    res.status(201).json({ message: 'Đặt hàng thành công', order: savedOrder });
  } catch (error) {
    console.error('Lỗi khi lưu đơn hàng:', error);
    res.status(500).json({ message: 'Lỗi server khi đặt hàng' });
  }
});

// API Lấy danh sách đơn hàng
app.get('/api/orders', async (req, res) => {
  try {
    // Tìm tất cả đơn hàng, sắp xếp theo thời gian mới nhất lên đầu (-1)
    const orders = await Order.find().sort({ createdAt: -1 });
    res.status(200).json(orders);
  } catch (error) {
    console.error('Lỗi khi lấy danh sách đơn hàng:', error);
    res.status(500).json({ message: 'Lỗi server khi lấy đơn hàng' });
  }
});