import React, { useState } from 'react';
import axios from 'axios';
import { Lock, User } from 'lucide-react';

const API_URL = 'http://localhost:5000/api';

export default function Login({ onLogin }) {
  const [formData, setFormData] = useState({ username: '', password: '' });
  const [errorMSG, setErrorMSG] = useState('');
  const [loading, setLoading] = useState(false);

  const handleChange = (e) => {
    setFormData({ ...formData, [e.target.name]: e.target.value });
  };

  const handleLogin = async (e) => {
    e.preventDefault();
    setErrorMSG('');
    setLoading(true);

    try {
      const res = await axios.post(`${API_URL}/login`, formData);
      const user = res.data;

      // Bảo vệ: Chỉ cho phép admin
      if (user.role !== 'admin') {
        setErrorMSG('Tài khoản của bạn không có quyền Quản trị viên!');
        setLoading(false);
        return;
      }

      // Lưu token và thông tin admin
      localStorage.setItem('adminToken', user.token);
      localStorage.setItem('adminName', user.username);
      
      onLogin(); // Báo hiệu App.jsx đã đăng nhập thành công
    } catch (err) {
      setErrorMSG(
        err.response?.data?.message || 'Lỗi kết nối Server, vui lòng thử lại.'
      );
    } finally {
      setLoading(false);
    }
  };

  return (
    <div style={{
      minHeight: '100vh',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      background: 'radial-gradient(circle at 50% 0%, #1e293b, #0B0F19 80%)',
    }}>
      <div className="glass-card" style={{ width: 400, padding: '40px 30px', textAlign: 'center' }}>
        <div style={{ width: 64, height: 64, backgroundColor: 'white', borderRadius: 16, display: 'flex', alignItems: 'center', justifyContent: 'center', margin: '0 auto 20px' }}>
          <span style={{ color: 'black', fontSize: 40, fontWeight: 900 }}>N</span>
        </div>
        <h2 style={{ color: 'white', fontSize: 24, fontWeight: 800, marginBottom: 8 }}>Trạm Điều Khiển</h2>
        <p style={{ color: 'var(--text-secondary)', marginBottom: 32, fontSize: 14 }}>Đăng nhập để vào Hệ thống Quản trị</p>

        {errorMSG && (
          <div style={{ backgroundColor: 'rgba(239, 68, 68, 0.15)', color: 'var(--accent-red)', padding: 12, borderRadius: 8, marginBottom: 20, fontSize: 13, border: '1px solid rgba(239, 68, 68, 0.3)' }}>
            {errorMSG}
          </div>
        )}

        <form onSubmit={handleLogin} style={{ textAlign: 'left' }}>
          <div className="form-group" style={{ position: 'relative' }}>
            <label className="form-label">Tài Khoản</label>
            <div style={{ position: 'relative' }}>
              <User size={18} color="var(--text-secondary)" style={{ position: 'absolute', top: 13, left: 14 }} />
              <input 
                required 
                type="text" 
                name="username" 
                className="form-control" 
                style={{ paddingLeft: 40 }} 
                placeholder="Nhập username..." 
                value={formData.username} 
                onChange={handleChange} 
              />
            </div>
          </div>

          <div className="form-group" style={{ position: 'relative', marginBottom: 30 }}>
            <label className="form-label">Mật Khẩu</label>
            <div style={{ position: 'relative' }}>
              <Lock size={18} color="var(--text-secondary)" style={{ position: 'absolute', top: 13, left: 14 }} />
              <input 
                required 
                type="password" 
                name="password" 
                className="form-control" 
                style={{ paddingLeft: 40 }} 
                placeholder="Nhập password..." 
                value={formData.password} 
                onChange={handleChange} 
              />
            </div>
          </div>

          <button 
            type="submit" 
            className="btn btn-primary" 
            style={{ width: '100%', padding: '14px', fontSize: 16, fontWeight: 700 }}
            disabled={loading}
          >
            {loading ? 'Đang Kiểm Tra...' : 'Truy Cập Hệ Thống'}
          </button>
        </form>
      </div>
    </div>
  );
}
