import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Package, Truck, CheckCircle, XCircle, X } from 'lucide-react';

const API_URL = 'http://localhost:5000/api';

export default function Orders() {
  const [orders, setOrders] = useState([]);
  const [loading, setLoading] = useState(true);
  const [selectedOrder, setSelectedOrder] = useState(null); // Trạng thái Modal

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
              <th>Sản Phẩm</th>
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
                <td>
                  <span 
                    style={{ color: 'var(--accent-blue)', cursor: 'pointer', fontWeight: 600, padding: '4px 8px', backgroundColor: 'rgba(59, 130, 246, 0.1)', borderRadius: 6 }}
                    onClick={() => setSelectedOrder(order)}
                  >
                    {order.items?.length || 0} món
                  </span>
                </td>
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

      {/* Order Details Modal */}
      {selectedOrder && (
        <div className="modal-overlay">
          <div className="modal-content" style={{ width: 600 }}>
            <div className="modal-header">
              <h2 className="modal-title">Chi Tiết Đơn Hàng #{selectedOrder._id.substring(0,8)}</h2>
              <button 
                className="btn" 
                style={{ padding: 4, background: 'transparent', color: 'var(--text-secondary)' }}
                onClick={() => setSelectedOrder(null)}
              >
                <X size={24} />
              </button>
            </div>
            
            <div style={{ marginBottom: 20, padding: 16, backgroundColor: 'rgba(0,0,0,0.2)', borderRadius: 12 }}>
              <p style={{ color: 'var(--text-secondary)', marginBottom: 8 }}>
                Khách hàng: <strong style={{color:'white'}}>{selectedOrder.customerName}</strong> ({selectedOrder.phone})
              </p>
              <p style={{ color: 'var(--text-secondary)' }}>
                Địa chỉ: <strong style={{color:'white'}}>{selectedOrder.address}</strong>
              </p>
            </div>

            <div style={{ maxHeight: 300, overflowY: 'auto' }}>
              <table className="premium-table" style={{ marginTop: 0 }}>
                <thead style={{ position: 'sticky', top: 0, backgroundColor: 'var(--bg-card)' }}>
                  <tr>
                    <th>Sản phẩm</th>
                    <th>Size</th>
                    <th>SL</th>
                    <th>Đơn giá</th>
                  </tr>
                </thead>
                <tbody>
                  {selectedOrder.items.map((item, idx) => {
                    const prod = item.productId; // Thanks to mongoose populate('items.productId')
                    return (
                      <tr key={idx}>
                        <td>
                          <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
                            {prod?.imageUrl ? (
                              <img src={prod.imageUrl} alt={prod?.name} style={{ width: 44, height: 44, objectFit: 'cover', borderRadius: 6, backgroundColor: '#fff' }} />
                            ) : (
                              <div style={{ width: 44, height: 44, backgroundColor: 'rgba(255,255,255,0.1)', borderRadius: 6 }}></div>
                            )}
                            <span style={{ fontWeight: 600, color: 'white' }}>{prod?.name || 'Sản phẩm đã xóa'}</span>
                          </div>
                        </td>
                        <td style={{ color: 'var(--text-secondary)', fontWeight: 600 }}>{item.size || 'N/A'}</td>
                        <td>{item.quantity}</td>
                        <td style={{ color: 'var(--accent-green)', fontWeight: 600 }}>{item.price.toLocaleString()} ₫</td>
                      </tr>
                    )
                  })}
                </tbody>
              </table>
            </div>

            <div className="modal-actions" style={{ justifyContent: 'space-between', alignItems: 'center', borderTop: '1px solid rgba(255,255,255,0.1)', paddingTop: 20 }}>
                <div style={{ fontSize: 18, color: 'white', fontWeight: 500 }}>
                  Tổng thanh toán: <strong style={{ color: 'var(--accent-green)', fontSize: 22 }}>{selectedOrder.totalAmount.toLocaleString()} ₫</strong>
                </div>
                <button className="btn btn-primary" onClick={() => setSelectedOrder(null)}>Trở về</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
