import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { UserCircle } from 'lucide-react';

const API_URL = 'http://localhost:5000/api';

export default function Customers() {
  const [users, setUsers] = useState([]);
  const [userOrderCounts, setUserOrderCounts] = useState({});
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchData();
  }, []);

  const fetchData = async () => {
    try {
      const [usersRes, ordersRes] = await Promise.all([
        axios.get(`${API_URL}/users`),
        axios.get(`${API_URL}/orders`)
      ]);

      const filteredUsers = usersRes.data.filter(u => u.role !== 'admin');
      
      const counts = {};
      ordersRes.data.forEach(order => {
        if (order.userId) {
            const uid = typeof order.userId === 'object' ? order.userId._id : order.userId;
            counts[uid] = (counts[uid] || 0) + 1;
        }
      });

      setUsers(filteredUsers);
      setUserOrderCounts(counts);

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
              <th>Lịch Sử Mua Hàng</th>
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
                <td style={{ color: 'var(--accent-green)', fontWeight: 600 }}>
                  {userOrderCounts[user._id] || 0} đơn
                </td>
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
