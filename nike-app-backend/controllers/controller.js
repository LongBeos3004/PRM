const Order = require('../models/Order');
const User = require('../models/User');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

const JWT_SECRET = 'chuoibimatcuanikeapp';

// ================= LOGIC AUTH =================
exports.register = async (req, res) => {
    try {
        const { username, password } = req.body;
        const existingUser = await User.findOne({ username });
        if (existingUser) return res.status(400).json({ message: 'Tên tài khoản đã tồn tại' });

        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(password, salt);

        const newUser = new User({ username, password: hashedPassword });
        await newUser.save();
        res.status(201).json({ message: 'Đăng ký thành công' });
    } catch (error) {
        res.status(500).json({ message: 'Lỗi server khi đăng ký' });
    }
};

exports.login = async (req, res) => {
    try {
        const { username, password } = req.body;
        const user = await User.findOne({ username });
        if (!user || !(await bcrypt.compare(password, user.password))) {
            return res.status(400).json({ message: 'Sai tên tài khoản hoặc mật khẩu' });
        }

        const token = jwt.sign({ userId: user._id, role: user.role }, JWT_SECRET, { expiresIn: '1d' });
        res.status(200).json({ token, username: user.username, role: user.role, message: 'Đăng nhập thành công' });
    } catch (error) {
        res.status(500).json({ message: 'Lỗi server khi đăng nhập' });
    }
};

// ================= LOGIC ĐƠN HÀNG =================
exports.createOrder = async (req, res) => {
    try {
        const { customerName, phone, address, totalAmount, items } = req.body;
        const newOrder = new Order({ customerName, phone, address, totalAmount, items, status: 'Pending' });
        const savedOrder = await newOrder.save();
        res.status(201).json({ message: 'Đặt hàng thành công', order: savedOrder });
    } catch (error) {
        res.status(500).json({ message: 'Lỗi server khi đặt hàng' });
    }
};

exports.getAllOrders = async (req, res) => {
    try {
        // Thêm populate để lấy thông tin sản phẩm nếu cần
        const orders = await Order.find().populate('items.productId').sort({ createdAt: -1 });
        res.status(200).json(orders);
    } catch (error) {
        res.status(500).json({ message: 'Lỗi server khi lấy đơn hàng' });
    }
};

// API MỚI: Cập nhật trạng thái đơn hàng (Dùng cho Flutter Admin)
exports.updateOrderStatus = async (req, res) => {
    try {
        const { status } = req.body;
        const updatedOrder = await Order.findByIdAndUpdate(
            req.params.id,
            { status: status },
            { new: true }
        );
        res.status(200).json(updatedOrder);
    } catch (error) {
        res.status(500).json({ message: 'Lỗi cập nhật trạng thái' });
    }
};

// API MỚI: Xóa đơn hàng
exports.deleteOrder = async (req, res) => {
    try {
        await Order.findByIdAndDelete(req.params.id);
        res.status(200).json({ message: 'Đã xóa đơn hàng' });
    } catch (error) {
        res.status(500).json({ message: 'Lỗi khi xóa đơn hàng' });
    }
};

// API: Tra cứu đơn hàng cho khách hàng bằng Số điện thoại
exports.getOrdersByPhone = async (req, res) => {
    try {
        const { phone } = req.params;
        const orders = await Order.find({ phone: phone })
                                  .populate('items.productId')
                                  .sort({ createdAt: -1 });
        res.status(200).json(orders);
    } catch (error) {
        res.status(500).json({ message: 'Lỗi khi tra cứu đơn hàng' });
    }
};