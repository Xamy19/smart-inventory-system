import { useNavigate } from 'react-router-dom';
import { Menu, LogOut, UserCircle } from 'lucide-react';
import { useAuth } from '../../hooks/useAuth';
import StatusBadge from '../common/StatusBadge';

export default function Topbar({ onMenuClick }) {
  const { user, logout } = useAuth();
  const navigate = useNavigate();

  const handleLogout = () => {
    logout();
    navigate('/login', { replace: true });
  };

  return (
    <header className="sticky top-0 z-20 flex h-16 shrink-0 items-center justify-between border-b border-slate-200 bg-white px-4 sm:px-6 no-print">
      <div className="flex items-center gap-3">
        <button
          type="button"
          onClick={onMenuClick}
          className="rounded-lg p-2 text-slate-500 hover:bg-slate-100 hover:text-slate-700 lg:hidden"
          aria-label="Open menu"
        >
          <Menu className="h-5 w-5" />
        </button>
        <div className="hidden text-xs font-medium text-slate-500 sm:block">
          Smart Inventory &amp; Sales Management System
        </div>
      </div>

      <div className="flex items-center gap-3">
        <StatusBadge status={user?.role} />
        <button
          type="button"
          onClick={() => navigate('/settings')}
          className="hidden items-center gap-1.5 rounded-lg px-2.5 py-1.5 text-sm font-medium text-slate-600 hover:bg-slate-100 hover:text-slate-900 sm:inline-flex"
        >
          <UserCircle className="h-4 w-4" />
          <span className="max-w-[140px] truncate">{user?.full_name}</span>
        </button>
        <button
          type="button"
          onClick={handleLogout}
          className="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 py-1.5 text-xs font-medium text-slate-700 hover:bg-slate-50"
        >
          <LogOut className="h-3.5 w-3.5" />
          Sign out
        </button>
      </div>
    </header>
  );
}
