import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Plus, Edit2, Trash2, X } from 'lucide-react';

const API_URL = 'http://localhost:5000/api';

export default function Products() {
  const [products, setProducts] = useState([]);
  const [loading, setLoading] = useState(true);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [saving, setSaving] = useState(false);
  
  // Trạng thái để biết đang ở chế độ THÊM hay SỬA
  const [editingId, setEditingId] = useState(null);
  
  const [formData, setFormData] = useState({
    name: '',
    price: '',
    description: '',
    imageUrl: '',
    category: 'Lifestyle',
    sizes: '38, 39, 40, 41, 42' 
  });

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

  const handleAddClick = () => {
    setFormData({
      name: '', price: '', description: '', imageUrl: '', category: 'Lifestyle', sizes: '38, 39, 40, 41, 42'
    });
    setEditingId(null);
    setIsModalOpen(true);
  };

  const handleEditClick = (product) => {
    setFormData({
      name: product.name || '',
      price: product.price || '',
      description: product.description || '',
      imageUrl: product.imageUrl || '',
      category: product.category || 'Lifestyle',
      sizes: product.sizes ? product.sizes.join(', ') : ''
    });
    setEditingId(product._id);
    setIsModalOpen(true);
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

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData(prev => ({ ...prev, [name]: value }));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setSaving(true);
    try {
      // Chuyển string sizes "38, 39" thành mảng số [38, 39]
      const sizeArray = formData.sizes.split(',').map(s => parseInt(s.trim())).filter(s => !isNaN(s));
      
      const payload = {
        ...formData,
        price: Number(formData.price),
        sizes: sizeArray
      };

      if (editingId) {
        // GỌI API ĐỂ CẬP NHẬT (PUT)
        const res = await axios.put(`${API_URL}/products/${editingId}`, payload);
        // Cập nhật lại UI không cần fetch lại
        setProducts(products.map(p => p._id === editingId ? res.data : p));
      } else {
        // GỌI API ĐỂ THÊM MỚI (POST)
        const res = await axios.post(`${API_URL}/products`, payload);
        setProducts([res.data, ...products]);
      }
      
      setIsModalOpen(false);
      setEditingId(null);
    } catch (error) {
      alert('Có lỗi xảy ra khi lưu sản phẩm!');
      console.error(error);
    } finally {
      setSaving(false);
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
        <button className="btn btn-primary" style={{ display: 'flex', alignItems: 'center', gap: 8 }} onClick={handleAddClick}>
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
                    <button 
                      className="btn" 
                      style={{ padding: 6, background: 'rgba(255,255,255,0.1)', color: 'white' }}
                      onClick={() => handleEditClick(product)}
                    >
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

      {/* Modal Thêm / Sửa Sản Phẩm */}
      {isModalOpen && (
        <div className="modal-overlay">
          <div className="modal-content">
            <div className="modal-header">
              <h2 className="modal-title">{editingId ? 'Chỉnh Sửa Sản Phẩm' : 'Thêm Sản Phẩm Mới'}</h2>
              <button 
                className="btn" 
                style={{ padding: 4, background: 'transparent', color: 'var(--text-secondary)' }}
                onClick={() => setIsModalOpen(false)}
              >
                <X size={24} />
              </button>
            </div>
            
            <form onSubmit={handleSubmit}>
              <div className="form-group">
                <label className="form-label">Tên sản phẩm *</label>
                <input required type="text" className="form-control" name="name" value={formData.name} onChange={handleChange} placeholder="Ví dụ: Nike Air Force 1" />
              </div>

              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16 }}>
                <div className="form-group">
                  <label className="form-label">Giá tiền (VNĐ) *</label>
                  <input required type="number" className="form-control" name="price" value={formData.price} onChange={handleChange} placeholder="VD: 2500000" />
                </div>
                <div className="form-group">
                  <label className="form-label">Danh mục</label>
                  <select className="form-control" name="category" value={formData.category} onChange={handleChange}>
                    <option value="Lifestyle">Lifestyle</option>
                    <option value="Running">Running</option>
                    <option value="Basketball">Basketball</option>
                    <option value="Football">Football</option>
                  </select>
                </div>
              </div>

              <div className="form-group">
                <label className="form-label">Link ảnh (URL) *</label>
                <input required type="text" className="form-control" name="imageUrl" value={formData.imageUrl} onChange={handleChange} placeholder="https://..." />
              </div>

              <div className="form-group">
                <label className="form-label">Các size (Cách nhau bởi dấu phẩy)</label>
                <input type="text" className="form-control" name="sizes" value={formData.sizes} onChange={handleChange} placeholder="38, 39, 40" />
              </div>

              <div className="form-group">
                <label className="form-label">Mô tả chi tiết *</label>
                <textarea required className="form-control" name="description" value={formData.description} onChange={handleChange} rows="3" placeholder="Đặc điểm nổi bật của giày..."></textarea>
              </div>

              <div className="modal-actions">
                <button type="button" className="btn" style={{ background: 'rgba(255,255,255,0.1)', color: 'white' }} onClick={() => setIsModalOpen(false)}>
                  Hủy Bỏ
                </button>
                <button type="submit" className="btn btn-primary" disabled={saving}>
                  {saving ? 'Đang Lưu...' : 'Hoàn Tất'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
