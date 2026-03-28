const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
require('dotenv').config();

const app = express();
app.use(express.json());
app.use(cors());

// Import Controller
const orderCtrl = require('./controllers/controller');
const productRoute = require('./routes/product');
const userRoute = require('./routes/user');
const vnpayRoute = require('./routes/vnpay');

// Routes
app.use('/api/products', productRoute);

// Auth Routes
app.post('/api/register', orderCtrl.register);
app.post('/api/login', orderCtrl.login);

// Order Routes
app.post('/api/orders', orderCtrl.createOrder);
app.get('/api/orders', orderCtrl.getAllOrders);
app.get('/api/orders/stats', orderCtrl.getOrderStats); // Trả về thống kê doanh thu
app.put('/api/orders/:id/status', orderCtrl.updateOrderStatus); // Route cập nhật trạng thái
app.delete('/api/orders/:id', orderCtrl.deleteOrder);           // Route xóa đơn hàng

// User Routes
app.get('/api/orders/user/:userId', orderCtrl.getOrdersByUser);
app.use('/api/users', userRoute);

// VNPay Routes
app.use('/api/vnpay', vnpayRoute);

// Kết nối MongoDB
mongoose.connect(process.env.MONGO_URI)
  .then(() => console.log('✅ Kết nối MongoDB thành công!'))
  .catch((err) => console.error('❌ Lỗi kết nối:', err));

app.get('/api', (req, res) => res.json({ message: "Nike API is Running..." }));

const PORT = process.env.PORT || 5000;
app.listen(PORT, '0.0.0.0', () => {
    console.log(`🚀 Server đang chạy tại cổng ${PORT}`);
});