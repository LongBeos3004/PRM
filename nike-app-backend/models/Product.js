const mongoose = require('mongoose');

const productSchema = new mongoose.Schema({
    name: { 
        type: String, 
        required: true 
    },
    price: { 
        type: Number, 
        required: true 
    },
    description: { 
        type: String, 
        required: true 
    },
    imageUrl: { 
        type: String, 
        required: true // Link ảnh giày
    },
    sizes: { 
        type: [Number], // Mảng chứa các size, ví dụ: [39, 40, 41, 42]
        default: [] 
    },
    category: {
        type: String, // Ví dụ: 'Running', 'Basketball', 'Lifestyle'
        default: 'Lifestyle'
    }
}, { 
    timestamps: true // Tự động thêm createdAt và updatedAt
});

module.exports = mongoose.model('Product', productSchema);