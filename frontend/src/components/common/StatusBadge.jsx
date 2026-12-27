const BADGE_MAP = {
  IN_STOCK: { label: 'In Stock', className: 'bg-emerald-50 text-emerald-700 ring-emerald-200' },
  LOW_STOCK: { label: 'Low Stock', className: 'bg-amber-50 text-amber-700 ring-amber-200' },
  OUT_OF_STOCK: { label: 'Out of Stock', className: 'bg-rose-50 text-rose-700 ring-rose-200' },
  COMPLETED: { label: 'Completed', className: 'bg-emerald-50 text-emerald-700 ring-emerald-200' },
  PENDING: { label: 'Pending', className: 'bg-amber-50 text-amber-700 ring-amber-200' },
  CANCELLED: { label: 'Cancelled', className: 'bg-slate-100 text-slate-600 ring-slate-200' },
  REFUNDED: { label: 'Refunded', className: 'bg-rose-50 text-rose-700 ring-rose-200' },
  ACTIVE: { label: 'Active', className: 'bg-emerald-50 text-emerald-700 ring-emerald-200' },
  INACTIVE: { label: 'Inactive', className: 'bg-slate-100 text-slate-600 ring-slate-200' },
  OPENING: { label: 'Opening', className: 'bg-sky-50 text-sky-700 ring-sky-200' },
  PURCHASE: { label: 'Purchase', className: 'bg-emerald-50 text-emerald-700 ring-emerald-200' },
  SALE: { label: 'Sale', className: 'bg-indigo-50 text-indigo-700 ring-indigo-200' },
  ADJUSTMENT: { label: 'Adjustment', className: 'bg-amber-50 text-amber-700 ring-amber-200' },
  RETURN: { label: 'Return', className: 'bg-purple-50 text-purple-700 ring-purple-200' },
  admin: { label: 'Admin', className: 'bg-brand-50 text-brand-700 ring-brand-200' },
  staff: { label: 'Staff', className: 'bg-slate-100 text-slate-700 ring-slate-200' },
};

export default function StatusBadge({ status, label }) {
  const entry = BADGE_MAP[status] || {
    label: label || String(status || 'Unknown'),
    className: 'bg-slate-100 text-slate-600 ring-slate-200',
  };

  return (
    <span
      className={`inline-flex items-center whitespace-nowrap rounded-full px-2.5 py-0.5 text-xs font-medium ring-1 ring-inset ${entry.className}`}
    >
      {label || entry.label}
    </span>
  );
}
