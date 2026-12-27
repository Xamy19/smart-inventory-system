import { AlertCircle, CheckCircle2, Info, AlertTriangle, X } from 'lucide-react';

const STYLES = {
  error: {
    box: 'border-rose-200 bg-rose-50 text-rose-800',
    icon: AlertCircle,
    iconColor: 'text-rose-500',
  },
  success: {
    box: 'border-emerald-200 bg-emerald-50 text-emerald-800',
    icon: CheckCircle2,
    iconColor: 'text-emerald-500',
  },
  warning: {
    box: 'border-amber-200 bg-amber-50 text-amber-800',
    icon: AlertTriangle,
    iconColor: 'text-amber-500',
  },
  info: {
    box: 'border-sky-200 bg-sky-50 text-sky-800',
    icon: Info,
    iconColor: 'text-sky-500',
  },
};

export default function Alert({ type = 'info', title, children, onClose, className = '' }) {
  const style = STYLES[type] || STYLES.info;
  const Icon = style.icon;

  return (
    <div className={`flex items-start gap-3 rounded-lg border px-4 py-3 text-sm ${style.box} ${className}`} role="alert">
      <Icon className={`mt-0.5 h-4 w-4 shrink-0 ${style.iconColor}`} />
      <div className="min-w-0 flex-1">
        {title && <p className="font-semibold">{title}</p>}
        <div className={title ? 'mt-0.5' : ''}>{children}</div>
      </div>
      {onClose && (
        <button
          type="button"
          onClick={onClose}
          className="rounded p-0.5 opacity-70 hover:opacity-100"
          aria-label="Dismiss"
        >
          <X className="h-4 w-4" />
        </button>
      )}
    </div>
  );
}
