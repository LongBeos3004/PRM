import { Routes, Route, NavLink } from 'react-router-dom';
import { LayoutDashboard, Package, ShoppingCart, Users, LogOut } from 'lucide-react';
import Dashboard from './pages/Dashboard';
import Products from './pages/Products';
import Orders from './pages/Orders';
import Customers from './pages/Customers';

function App() {
  return (
    <div className="layout-container">
      {/* Sidebar */}
      <aside className="sidebar">
        <div className="sidebar-logo">
          <div style={{ width: 32, height: 32, backgroundColor: 'white', borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <span style={{ color: 'black', fontSize: 20 }}>N</span>
          </div>
          NIKE PRO
        </div>
        
        <nav style={{ flex: 1, display: 'flex', flexDirection: 'column' }}>
          <NavLink to="/" className={({isActive}) => isActive ? "nav-item active" : "nav-item"}>
            <LayoutDashboard size={20} /> Thống Kê
          </NavLink>
          <NavLink to="/products" className={({isActive}) => isActive ? "nav-item active" : "nav-item"}>
            <Package size={20} /> Sản Phẩm
          </NavLink>
          <NavLink to="/orders" className={({isActive}) => isActive ? "nav-item active" : "nav-item"}>
            <ShoppingCart size={20} /> Đơn Hàng
          </NavLink>
          <NavLink to="/customers" className={({isActive}) => isActive ? "nav-item active" : "nav-item"}>
            <Users size={20} /> Khách Hàng
          </NavLink>
        </nav>

        <div style={{ padding: '0 16px', marginTop: 'auto' }}>
          <button className="nav-item" style={{ width: '100%', border: 'none', background: 'transparent', cursor: 'pointer', color: '#ef4444' }}>
            <LogOut size={20} /> Đăng Xuất
          </button>
        </div>
      </aside>

      {/* Main Content */}
      <main className="main-content">
        <Routes>
          <Route path="/" element={<Dashboard />} />
          <Route path="/products" element={<Products />} />
          <Route path="/orders" element={<Orders />} />
          <Route path="/customers" element={<Customers />} />
        </Routes>
      </main>
    </div>
  )
}

export default App;
