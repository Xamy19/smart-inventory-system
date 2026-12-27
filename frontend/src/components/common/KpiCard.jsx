const TONES = {
  brand: 'bg-brand-50 text-brand-600',
  emerald: 'bg-emerald-50 text-emerald-600',
  amber: 'bg-amber-50 text-amber-600',
  rose: 'bg-rose-50 text-rose-600',
  sky: 'bg-sky-50 text-sky-600',
  slate: 'bg-slate-100 text-slate-600',
};

export default function KpiCard({ title, value, subtitle, icon: Icon, tone = 'brand', onClick }) {
  const Component = onClick ? 'button' : 'div';
  return (
    <Component
      type={onClick ? 'button' : undefined}
      onClick={onClick}
      className={`card flex w-full items-start justify-between p-5 text-left ${
        onClick ? 'transition-colors hover:border-brand-300 hover:bg-slate-50/60' : ''
      }`}
    >
      <div className="min-w-0 flex-1 pr-3">
        <p className="text-xs font-medium uppercase tracking-wide text-slate-500">{title}</p>
        <p className="mt-2 truncate text-2xl font-semibold tracking-tight text-slate-900">{value}</p>
        {subtitle && <p className="mt-1 truncate text-xs text-slate-500">{subtitle}</p>}
      </div>
      {Icon && (
        <div className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-lg ${TONES[tone] || TONES.brand}`}>
          <Icon className="h-5 w-5" />
        </div>
      )}
    </Component>
  );
}
