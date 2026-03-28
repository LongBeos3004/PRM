const Order = require('../models/Order');
const User = require('../models/User');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

const JWT_SECRET = 'chuoibimatcuanikeapp';

// ================= LOGIC AUTH =================
exports.register = async (req, res) => {
    try {
        const { username, password, email, phone } = req.body; // Thêm email, phone

        const existingUser = await User.findOne({ $or: [{ username }, { email }, { phone }] });
        if (existingUser) return res.status(400).json({ message: 'Tài khoản, Email hoặc SĐT đã tồn tại' });

        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(password, salt);

        const newUser = new User({
            username,
            password: hashedPassword,
            email,
            phone
        });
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

        // Trả thêm email và phone về cho Flutter lưu giữ
        res.status(200).json({
            token,
            userId: user._id,
            username: user.username,
            email: user.email,
            phone: user.phone,
            role: user.role,
            message: 'Đăng nhập thành công'
        });
    } catch (error) {
        res.status(500).json({ message: 'Lỗi server khi đăng nhập' });
    }
};

// ================= LOGIC ĐƠN HÀNG =================
exports.createOrder = async (req, res) => {
    try {
        const { userId, customerName, phone, address, totalAmount, items } = req.body; // Nhận userId từ Flutter

        const newOrder = new Order({
            userId, // Lưu ID của chủ tài khoản
            customerName,
            phone,
            address,
            totalAmount,
            items,
            status: 'Pending'
        });

        const savedOrder = await newOrder.save();
        res.status(201).json({ message: 'Đặt hàng thành công', order: savedOrder });
    } catch (error) {
        res.status(500).json({ message: 'Lỗi server khi đặt hàng' });
    }
};

// API: Tra cứu đơn hàng CHỈ CỦA USER ĐÓ (Dùng userId)
exports.getOrdersByUser = async (req, res) => {
    try {
        const { userId } = req.params;
        const orders = await Order.find({ userId: userId }) // Tìm theo userId thay vì phone
            .populate('items.productId')
            .sort({ createdAt: -1 });
        res.status(200).json(orders);
    } catch (error) {
        res.status(500).json({ message: 'Lỗi khi tra cứu đơn hàng' });
    }
};

// Giữ nguyên các hàm Admin cũ...
exports.getAllOrders = async (req, res) => {
    try {
        const orders = await Order.find().populate('items.productId').sort({ createdAt: -1 });
        res.status(200).json(orders);
    } catch (error) {
        res.status(500).json({ message: 'Lỗi server khi lấy đơn hàng' });
    }
};

exports.updateOrderStatus = async (req, res) => {
    try {
        const { status } = req.body;
        const updatedOrder = await Order.findByIdAndUpdate(req.params.id, { status }, { new: true });
        res.status(200).json(updatedOrder);
    } catch (error) {
        res.status(500).json({ message: 'Lỗi cập nhật trạng thái' });
    }
};

exports.deleteOrder = async (req, res) => {
    try {
        await Order.findByIdAndDelete(req.params.id);
        res.status(200).json({ message: 'Đã xóa đơn hàng' });
    } catch (error) {
        res.status(500).json({ message: 'Lỗi khi xóa đơn hàng' });
    }
};

exports.getOrderStats = async (req, res) => {
    try {
        // Gom nhóm đơn hàng theo ngày và tính tổng tiền
        const stats = await Order.aggregate([
            {
                $group: {
                    _id: { $dateToString: { format: "%Y-%m-%d", date: "$createdAt" } },
                    totalRevenue: { $sum: "$totalAmount" },
                    orderCount: { $sum: 1 }
                }
            },
            { $sort: { _id: 1 } }, // Sắp xếp tăng dần theo ngày
            { $limit: 7 } // Theo dõi 7 ngày gần đây
        ]);
        res.status(200).json(stats);
    } catch (error) {
        res.status(500).json({ message: 'Lỗi server khi lấy thống kê doanh thu' });
    }
};