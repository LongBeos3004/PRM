import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Plus, Edit2, Trash2 } from 'lucide-react';

const API_URL = 'http://localhost:5000/api';

export default function Products() {
  const [products, setProducts] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchProducts();
  }, []);

  const fetchProducts = async () => {
    try {
      const res = await axios.get(`${API_URL}/products`);
      setProducts(res.data);
    } catch (error) {
      console.error("Lỗi lấy sản phẩm", error);
    } finally {
      setLoading(false);
    }
  };

  const deleteProduct = async (id) => {
    if (window.confirm('Bạn có chắc muốn xóa sản phẩm này?')) {
      try {
        await axios.delete(`${API_URL}/products/${id}`);
        setProducts(products.filter(p => p._id !== id));
      } catch (error) {
        alert('Lỗi xóa sản phẩm');
      }
    }
  };

  if (loading) return <div className="page-title">Đang tải danh sách...</div>;

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 32 }}>
        <div>
          <h1 className="page-title">Quản Lý Sản Phẩm {products.length > 0 && `(${products.length})`}</h1>
          <p className="page-subtitle" style={{marginBottom: 0}}>Kiểm soát kho hàng và thuộc tính giày.</p>
        </div>
        <button className="btn btn-primary" style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
          <Plus size={18} /> Thêm Sản Phẩm Mới
        </button>
      </div>

      <div className="glass-card table-container">
        <table className="premium-table">
          <thead>
            <tr>
              <th>Hình ảnh</th>
              <th>Tên Giày</th>
              <th>Hãng/Danh mục</th>
              <th>Giá Tiền</th>
              <th>Size</th>
              <th>Hành Động</th>
            </tr>
          </thead>
          <tbody>
            {products.map(product => (
              <tr key={product._id}>
                <td>
                  <img 
                    src={product.imageUrl} 
                    alt={product.name} 
                    style={{ width: 60, height: 60, objectFit: 'cover', borderRadius: 8, backgroundColor: '#fff' }}
                  />
                </td>
                <td style={{ fontWeight: 600, color: 'white' }}>{product.name}</td>
                <td>
                  <span className="badge info">{product.category || 'Sneaker'}</span>
                </td>
                <td style={{ color: 'var(--accent-green)', fontWeight: 600 }}>
                  {product.price.toLocaleString()} ₫
                </td>
                <td>{product.sizes ? product.sizes.join(', ') : 'N/A'}</td>
                <td>
                  <div style={{ display: 'flex', gap: 12 }}>
                    <button className="btn" style={{ padding: 6, background: 'rgba(255,255,255,0.1)', color: 'white' }}>
                      <Edit2 size={16} />
                    </button>
                    <button className="btn btn-danger" style={{ padding: 6 }} onClick={() => deleteProduct(product._id)}>
                      <Trash2 size={16} />
                    </button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {products.length === 0 && (
          <div style={{ padding: '40px 0', textAlign: 'center', color: 'var(--text-secondary)' }}>
            Chưa có sản phẩm nào trong kho.
          </div>
        )}
      </div>
    </div>
  );
}
