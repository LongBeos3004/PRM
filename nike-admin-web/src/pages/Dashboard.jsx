import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { BarChart, Bar, XAxis, Tooltip, ResponsiveContainer, Cell } from 'recharts';
import { Package, ShoppingCart, TrendingUp } from 'lucide-react';

const API_URL = 'http://localhost:5000/api';

export default function Dashboard() {
  const [stats, setStats] = useState({ ordersCount: 0, productsCount: 0, revenue: [] });
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchDashboardData = async () => {
      try {
        const [ordersRes, productsRes, statsRes] = await Promise.all([
          axios.get(`${API_URL}/orders`),
          axios.get(`${API_URL}/products`),
          axios.get(`${API_URL}/orders/stats`)
        ]);
        
        // Format revenue data
        const formattedRevenue = statsRes.data.map(item => {
          const dateStr = item._id.toString();
          const dayMonth = dateStr.length >= 5 ? dateStr.substring(dateStr.length - 5) : dateStr;
          return {
            name: dayMonth.replace('-', '/'),
            revenue: item.totalRevenue
          };
        });

        setStats({
          ordersCount: ordersRes.data.length,
          productsCount: productsRes.data.length,
          revenue: formattedRevenue
        });
      } catch (error) {
        console.error("Lỗi tải dữ liệu dashboard", error);
      } finally {
        setLoading(false);
      }
    };

    fetchDashboardData();
  }, []);

  if (loading) return <div className="page-title">Đang tải dữ liệu...</div>;

  return (
    <div>
      <h1 className="page-title">Tổng Quan Doanh Thu</h1>
      <p className="page-subtitle">Theo dõi hoạt động kinh doanh của cửa hàng ngay hôm nay.</p>

      <div className="stats-grid">
        <div className="glass-card">
          <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
            <div style={{ padding: 12, backgroundColor: 'rgba(59, 130, 246, 0.15)', borderRadius: 12, color: 'var(--accent-blue)' }}>
              <Package size={24} />
            </div>
            <div>
              <div className="stat-label">SẢN PHẨM TRONG KHO</div>
              <div className="stat-value">{stats.productsCount}</div>
            </div>
          </div>
        </div>

        <div className="glass-card">
          <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
            <div style={{ padding: 12, backgroundColor: 'rgba(245, 158, 11, 0.15)', borderRadius: 12, color: 'var(--accent-orange)' }}>
              <ShoppingCart size={24} />
            </div>
            <div>
              <div className="stat-label">ĐƠN HÀNG ĐÃ ĐẶT</div>
              <div className="stat-value">{stats.ordersCount}</div>
            </div>
          </div>
        </div>
      </div>

      <div className="glass-card" style={{ height: 400 }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 24 }}>
          <TrendingUp color="var(--accent-green)" />
          <h2 style={{ fontSize: 18, color: 'white' }}>Biểu đồ doanh thu 7 ngày gần nhất</h2>
        </div>
        <ResponsiveContainer width="100%" height="85%">
          <BarChart data={stats.revenue}>
            <XAxis dataKey="name" stroke="var(--text-secondary)" tickLine={false} axisLine={false} />
            <Tooltip 
              cursor={{ fill: 'rgba(255,255,255,0.05)' }}
              contentStyle={{ backgroundColor: '#1e293b', border: '1px solid rgba(255,255,255,0.1)', borderRadius: 12, color: 'white' }}
              itemStyle={{ color: 'var(--accent-green)', fontWeight: 'bold' }}
              formatter={(value) => [`${value.toLocaleString()} ₫`, 'Doanh thu']}
            />
            <Bar dataKey="revenue" radius={[6, 6, 0, 0]}>
              {stats.revenue.map((entry, index) => (
                <Cell key={`cell-${index}`} fill="var(--accent-blue)" />
              ))}
            </Bar>
          </BarChart>
        </ResponsiveContainer>
      </div>
    </div>
  );
}
