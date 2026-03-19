const mongoose = require('mongoose');

const userSchema = new mongoose.Schema({
  username: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  // Trường role này chính là bước đệm để lát nữa ta làm Hướng 2 (Admin)
  // Mặc định ai đăng ký cũng chỉ là 'user' (khách hàng)
  role: { type: String, default: 'user' }, 
  createdAt: { type: Date, default: Date.now }
});

module.exports = mongoose.model('User', userSchema);