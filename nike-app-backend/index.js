const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
require('dotenv').config();

const app = express();

const Order = require('./models/Order');
const User = require('./models/User');
const Product = require('./models/Product');

// Chìa khóa bí mật để tạo Token
const JWT_SECRET = 'chuoibimatcuanikeapp';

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
const PORT = 5000;
app.listen(PORT, '0.0.0.0', () => {
    console.log(`Server dang chay tai cong ${PORT}`);
});

// ================= API ĐĂNG KÝ =================
app.post('/api/register', async (req, res) => {
  try {
    const { username, password } = req.body;

    // Kiểm tra xem user đã tồn tại chưa
    const existingUser = await User.findOne({ username });
    if (existingUser) {
      return res.status(400).json({ message: 'Ten tai khoan da ton tai' });
    }

    // Mã hóa mật khẩu
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(password, salt);

    // Tạo user mới
    const newUser = new User({
      username,
      password: hashedPassword
    });

    await newUser.save();
    res.status(201).json({ message: 'Dang ky thanh cong' });
  } catch (error) {
    console.error('Lỗi đăng ký:', error);
    res.status(500).json({ message: 'Loi server khi dang ky' });
  }
});

// ================= API ĐĂNG NHẬP =================
app.post('/api/login', async (req, res) => {
  try {
    const { username, password } = req.body;

    // Tìm user trong database
    const user = await User.findOne({ username });
    if (!user) {
      return res.status(400).json({ message: 'Sai ten tai khoan hoac mat khau' });
    }

    // So sánh mật khẩu
    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(400).json({ message: 'Sai ten tai khoan hoac mat khau' });
    }

    // Tạo Token (thẻ ra vào), có chứa id và role của user, hạn dùng 1 ngày (24h)
    const token = jwt.sign(
      { userId: user._id, role: user.role },
      JWT_SECRET,
      { expiresIn: '1d' }
    );

    // Trả token về cho App Flutter
    res.status(200).json({
      token: token,
      username: user.username,
      role: user.role,
      message: 'Dang nhap thanh cong'
    });
  } catch (error) {
    console.error('Lỗi đăng nhập:', error);
    res.status(500).json({ message: 'Loi server khi dang nhap' });
  }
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
