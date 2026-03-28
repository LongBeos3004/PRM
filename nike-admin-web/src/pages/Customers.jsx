import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { UserCircle } from 'lucide-react';

const API_URL = 'http://localhost:5000/api';

export default function Customers() {
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchUsers();
  }, []);

  const fetchUsers = async () => {
    try {
      const res = await axios.get(`${API_URL}/users`);
      // Thử lọc bỏ nếu có trường role là admin (nếu backend hỗ trợ)
      setUsers(res.data.filter(u => u.role !== 'admin'));
    } catch (error) {
      console.error("Lỗi lấy danh sách khách hàng", error);
    } finally {
      setLoading(false);
    }
  };

  if (loading) return <div className="page-title">Đang tải danh sách...</div>;

  return (
    <div>
      <h1 className="page-title">Hồ Sơ Khách Hàng {users.length > 0 && `(${users.length})`}</h1>
      <p className="page-subtitle">Quản lý tài khoản đăng ký trên hệ thống.</p>

      <div className="glass-card table-container">
        <table className="premium-table">
          <thead>
            <tr>
              <th>Khách Hàng</th>
              <th>Email</th>
              <th>Số Điện Thoại</th>
              <th>Ngày Tham Gia</th>
            </tr>
          </thead>
          <tbody>
            {users.map(user => (
              <tr key={user._id}>
                <td>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
                    <UserCircle size={32} color="var(--accent-blue)" />
                    <span style={{fontWeight: 600, color: 'white'}}>{user.username}</span>
                  </div>
                </td>
                <td style={{ color: 'var(--text-secondary)' }}>{user.email || 'Chưa cập nhật'}</td>
                <td style={{ color: 'var(--text-secondary)' }}>{user.phone || 'Chưa cập nhật'}</td>
                <td style={{ color: 'var(--text-secondary)' }}>
                  {user.createdAt ? new Date(user.createdAt).toLocaleDateString('vi-VN') : 'N/A'}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {users.length === 0 && (
          <div style={{ padding: '40px 0', textAlign: 'center', color: 'var(--text-secondary)' }}>
            Chưa có khách hàng nào đăng ký.
          </div>
        )}
      </div>
    </div>
  );
}
