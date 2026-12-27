import { createContext, useCallback, useContext, useMemo, useState } from 'react';
import { CheckCircle2, AlertCircle, Info, X } from 'lucide-react';

const ToastContext = createContext(null);

const TONE = {
  success: { box: 'border-emerald-200 bg-white text-slate-800', icon: CheckCircle2, color: 'text-emerald-600' },
  error: { box: 'border-rose-200 bg-white text-slate-800', icon: AlertCircle, color: 'text-rose-600' },
  info: { box: 'border-slate-200 bg-white text-slate-800', icon: Info, color: 'text-brand-600' },
};

export function ToastProvider({ children }) {
  const [toasts, setToasts] = useState([]);

  const remove = useCallback((id) => {
    setToasts((prev) => prev.filter((t) => t.id !== id));
  }, []);

  const push = useCallback(
    (type, message, duration = 4000) => {
      const id = `${Date.now()}-${Math.random().toString(36).slice(2, 7)}`;
      setToasts((prev) => [...prev.slice(-3), { id, type, message }]);
      if (duration > 0) {
        setTimeout(() => remove(id), duration);
      }
    },
    [remove]
  );

  const api = useMemo(
    () => ({
      success: (msg) => push('success', msg),
      error: (msg) => push('error', msg, 5500),
      info: (msg) => push('info', msg),
    }),
    [push]
  );

  return (
    <ToastContext.Provider value={api}>
      {children}
      <div className="fixed bottom-4 right-4 z-[60] flex w-full max-w-sm flex-col gap-2 px-4 sm:px-0 no-print">
        {toasts.map((t) => {
          const style = TONE[t.type] || TONE.info;
          const Icon = style.icon;
          return (
            <div
              key={t.id}
              className={`flex items-start gap-2.5 rounded-lg border p-3.5 shadow-lg ${style.box}`}
              role="status"
            >
              <Icon className={`mt-0.5 h-4 w-4 shrink-0 ${style.color}`} />
              <p className="flex-1 text-sm font-medium">{t.message}</p>
              <button
                type="button"
                onClick={() => remove(t.id)}
                className="rounded p-0.5 text-slate-400 hover:bg-slate-100 hover:text-slate-600"
                aria-label="Close notification"
              >
                <X className="h-4 w-4" />
              </button>
            </div>
          );
        })}
      </div>
    </ToastContext.Provider>
  );
}

export function useToast() {
  const ctx = useContext(ToastContext);
  if (!ctx) throw new Error('useToast must be used inside ToastProvider');
  return ctx;
}
