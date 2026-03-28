import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Package, Truck, CheckCircle, XCircle } from 'lucide-react';

const API_URL = 'http://localhost:5000/api';

export default function Orders() {
  const [orders, setOrders] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchOrders();
  }, []);

  const fetchOrders = async () => {
    try {
      const res = await axios.get(`${API_URL}/orders`);
      setOrders(res.data);
    } catch (error) {
      console.error("Lỗi lấy đơn hàng", error);
    } finally {
      setLoading(false);
    }
  };

  const updateStatus = async (id, newStatus) => {
    try {
      await axios.put(`${API_URL}/orders/${id}/status`, { status: newStatus });
      setOrders(orders.map(o => o._id === id ? { ...o, status: newStatus } : o));
    } catch (error) {
      alert('Lỗi cập nhật trạng thái');
    }
  };

  const getStatusBadge = (status) => {
    switch(status) {
      case 'Pending': return <span className="badge warning"><Package size={12} style={{marginRight: 4, display:'inline'}}/> Chờ Duyệt</span>;
      case 'Shipping': return <span className="badge info"><Truck size={12} style={{marginRight: 4, display:'inline'}}/> Đang Giao</span>;
      case 'Delivered': return <span className="badge success"><CheckCircle size={12} style={{marginRight: 4, display:'inline'}}/> Thành Công</span>;
      case 'Cancelled': return <span className="badge danger"><XCircle size={12} style={{marginRight: 4, display:'inline'}}/> Đã Hủy</span>;
      default: return <span className="badge">{status}</span>;
    }
  };

  if (loading) return <div className="page-title">Đang tải danh sách...</div>;

  return (
    <div>
      <h1 className="page-title">Xử Lý Đơn Hàng {orders.length > 0 && `(${orders.length})`}</h1>
      <p className="page-subtitle">Theo dõi trạng thái và đóng gói sản phẩm gửi đi.</p>

      <div className="glass-card table-container">
        <table className="premium-table">
          <thead>
            <tr>
              <th>Mã Đơn</th>
              <th>Khách Hàng</th>
              <th>Số Lượng</th>
              <th>Tổng Tiền</th>
              <th>Trạng Thái</th>
              <th>Hành Động</th>
            </tr>
          </thead>
          <tbody>
            {orders.map(order => (
              <tr key={order._id}>
                <td style={{fontFamily: 'monospace', color: 'var(--text-secondary)'}}>#{order._id.substring(0,8)}</td>
                <td>
                  <div style={{fontWeight: 600, color: 'white'}}>{order.customerName}</div>
                  <div style={{fontSize: 12, color: 'var(--text-secondary)'}}>{order.phone}</div>
                </td>
                <td>{order.items?.length || 0} món</td>
                <td style={{ color: 'var(--accent-green)', fontWeight: 600 }}>
                  {order.totalAmount.toLocaleString()} ₫
                </td>
                <td>{getStatusBadge(order.status)}</td>
                <td>
                  <select 
                    className="btn" 
                    style={{ background: 'rgba(255,255,255,0.1)', color: 'white', outline: 'none', border: '1px solid rgba(255,255,255,0.2)' }}
                    value={order.status}
                    onChange={(e) => updateStatus(order._id, e.target.value)}
                  >
                    <option style={{color:'black'}} value="Pending">Chờ duyệt</option>
                    <option style={{color:'black'}} value="Shipping">Giao hàng</option>
                    <option style={{color:'black'}} value="Delivered">Hoàn thành</option>
                    <option style={{color:'black'}} value="Cancelled">Hủy đơn</option>
                  </select>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {orders.length === 0 && (
          <div style={{ padding: '40px 0', textAlign: 'center', color: 'var(--text-secondary)' }}>
            Chưa có đơn hàng nào.
          </div>
        )}
      </div>
    </div>
  );
}
