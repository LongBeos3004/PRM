const express = require('express');
const router = express.Router();
const Order = require('../models/Order');

// API: Lấy danh sách toàn bộ đơn hàng (Sắp xếp đơn mới nhất lên đầu)
router.get('/', async (req, res) => {
    try {
        const orders = await Order.find()
            .populate('items.productId') // Kết nối để lấy thông tin sản phẩm
            .sort({ createdAt: -1 });
        res.json(orders);
    } catch (err) {
        res.status(500).json({ message: "Lỗi lấy đơn hàng", error: err });
    }
});

// API: Xóa đơn hàng (nếu cần dọn dẹp kho)
router.delete('/:id', async (req, res) => {
    try {
        await Order.findByIdAndDelete(req.params.id);
        res.json({ message: "Đã xóa đơn hàng" });
    } catch (err) {
        res.status(500).json({ message: "Lỗi khi xóa" });
    }
});

// Cập nhật trạng thái đơn hàng
router.put('/:id/status', async (req, res) => {
    try {
        const { status } = req.body; // Các giá trị: 'Pending', 'Shipping', 'Delivered', 'Cancelled'
        const updatedOrder = await Order.findByIdAndUpdate(
            req.params.id, 
            { status: status }, 
            { new: true }
        );
        res.json(updatedOrder);
    } catch (err) {
        res.status(400).json({ message: "Không thể cập nhật trạng thái" });
    }
});

module.exports = router;