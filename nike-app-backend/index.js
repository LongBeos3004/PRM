const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
require('dotenv').config();

const app = express();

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