const express = require('express');
const router = express.Router();
const User = require('../models/User');

// Route: PUT /api/users/:id
router.put('/:id', async (req, res) => {
    try {
      const { email, phone } = req.body;
      
      // Tìm và cập nhật user theo ID
      const updatedUser = await User.findByIdAndUpdate(
        req.params.id,
        { email, phone },
        { new: true } // Trả về dữ liệu SAU KHI đã cập nhật
      );
  
      if (!updatedUser) {
        return res.status(404).json({ message: "Không tìm thấy người dùng" });
      }
  
      res.json({
        message: "Cập nhật thành công",
        email: updatedUser.email,
        phone: updatedUser.phone
      });
    } catch (error) {
      res.status(500).json({ message: "Lỗi server", error: error.message });
    }
  });

  router.get('/', async (req, res) => {
    try {
        // Lấy tất cả user, có thể loại trừ password cho an toàn
        const users = await User.find().select('-password'); 
        res.json(users);
    } catch (error) {
        res.status(500).json({ message: "Lỗi Server", error: error.message });
    }
});

  module.exports = router;