const express = require('express');
const router = express.Router();
const Product = require('../models/Product'); // Import cái Khuôn (Model) mình vừa tạo

// 1. API: THÊM MỘT ĐÔI GIÀY MỚI (POST)
router.post('/', async (req, res) => {
    try {
        // Lấy dữ liệu người dùng gửi lên từ req.body và nhét vào Khuôn Product
        const newProduct = new Product(req.body); 
        
        // Lưu vào MongoDB
        const savedProduct = await newProduct.save(); 
        
        // Trả về dữ liệu đôi giày vừa lưu thành công (Mã 201: Created)
        res.status(201).json(savedProduct); 
    } catch (err) {
        res.status(500).json({ message: "Lỗi server khi thêm sản phẩm", error: err });
    }
});

// 2. API: LẤY DANH SÁCH GIÀY CÓ LỌC VÀ SẮP XẾP (GET)
router.get('/', async (req, res) => {
    try {
        const { sort, category } = req.query;
        
        let query = {};
        if (category && category !== 'Tất cả') {
            // Case-insensitive search for category
            query.category = { $regex: new RegExp('^' + category + '$', 'i') };
        }

        let sortObj = { createdAt: -1 }; // Mặc định mới nhất
        if (sort === 'price_asc') {
            sortObj = { price: 1 };
        } else if (sort === 'price_desc') {
            sortObj = { price: -1 };
        }

        // Tìm toàn bộ dữ liệu dựa theo bộ lọc và sắp xếp
        const products = await Product.find(query).sort(sortObj); 
        res.status(200).json(products); 
    } catch (err) {
        res.status(500).json({ message: "Lỗi server khi lấy danh sách", error: err });
    }
});

// 3. API: XÓA SẢN PHẨM (DELETE)
router.delete('/:id', async (req, res) => {
    try {
        console.log("Đang yêu cầu xóa ID:", req.params.id);
        const deletedProduct = await Product.findByIdAndDelete(req.params.id);
        
        if (!deletedProduct) {
            return res.status(404).json({ message: "Không tìm thấy sản phẩm để xóa" });
        }
        
        res.status(200).json({ message: "Xóa thành công!" });
    } catch (err) {
        console.error("Lỗi khi xóa:", err);
        res.status(500).json({ message: "Lỗi server khi xóa", error: err });
    }
});

// 4. API: CẬP NHẬT SẢN PHẨM (PUT)
router.put('/:id', async (req, res) => {
    try {
        const updatedProduct = await Product.findByIdAndUpdate(
            req.params.id, 
            req.body, 
            { new: true } // Trả về dữ liệu mới sau khi sửa
        );
        if (!updatedProduct) {
            return res.status(404).json({ message: "Không tìm thấy sản phẩm" });
        }
        res.status(200).json(updatedProduct);
    } catch (err) {
        res.status(500).json({ message: "Lỗi khi cập nhật", error: err });
    }
});

module.exports = router;