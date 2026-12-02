import {
  AlertTriangle,
  Headphones,
  Package,
  ReceiptText,
  Smartphone,
  TrendingUp,
  Wallet,
} from 'lucide-react';
import { Dictionary, formatPkr } from '../i18n/translations';
import { PosStage1State, ProductRecord } from '../types/pos';

interface DashboardViewProps {
  state: PosStage1State;
  t: Dictionary;
  onAddPhone: () => void;
  onAddAccessory: () => void;
  onEditProduct: (product: ProductRecord) => void;
}

export function DashboardView({
  state,
  t,
  onAddPhone,
  onAddAccessory,
  onEditProduct,
}: DashboardViewProps) {
  const isUrdu = state.locale === 'ur';
  const activeProducts = state.products.filter((p) => p.isActive);

  const getInStockCount = (p: ProductRecord) => {
    if (p.productType === 'phone') {
      return state.imeis.filter(
        (i) => i.productId === p.id && i.status === 'in_stock',
      ).length;
    }
    return p.stockQuantity;
  };

  const getProductValue = (p: ProductRecord) => {
    if (p.productType === 'phone') {
      return state.imeis
        .filter((i) => i.productId === p.id && i.status === 'in_stock')
        .reduce((sum, i) => sum + i.purchasePricePkr, 0);
    }
    return p.stockQuantity * p.purchasePricePkr;
  };

  const totalStockValue = activeProducts.reduce(
    (sum, p) => sum + getProductValue(p),
    0,
  );

  const lowStockItems = activeProducts.filter((p) => {
    const count = getInStockCount(p);
    return p.productType === 'phone' ? count <= 1 : count <= p.minStockLevel;
  });

  const categoryMap = new Map<
    number,
    { label: string; valuePkr: number; units: number }
  >();

  for (const p of activeProducts) {
    const cat = state.categories.find((c) => c.id === p.categoryId);
    const label = cat
      ? isUrdu && cat.nameUr
        ? cat.nameUr
        : cat.name
      : 'Other';
    const prev = categoryMap.get(p.categoryId) ?? {
      label,
      valuePkr: 0,
      units: 0,
    };
    categoryMap.set(p.categoryId, {
      label,
      valuePkr: prev.valuePkr + getProductValue(p),
      units: prev.units + getInStockCount(p),
    });
  }

  const categoryBreakdown = Array.from(categoryMap.values()).sort(
    (a, b) => b.valuePkr - a.valuePkr,
  );
  const maxCategoryValue = Math.max(
    1,
    ...categoryBreakdown.map((c) => c.valuePkr),
  );

  const kpis = [
    {
      label: t.todaysSales,
      value: formatPkr(0),
      accent: 'text-teal-700',
      icon: ReceiptText,
    },
    {
      label: t.todaysProfit,
      value: formatPkr(0),
      accent: 'text-emerald-600',
      icon: TrendingUp,
    },
    {
      label: t.totalProducts,
      value: String(activeProducts.length),
      accent: 'text-slate-900',
      icon: Package,
    },
    {
      label: t.totalStockValue,
      value: formatPkr(totalStockValue),
      accent: 'text-teal-800',
      icon: Wallet,
    },
    {
      label: t.customerOutstanding,
      value: formatPkr(0),
      accent: 'text-amber-600',
      icon: ReceiptText,
    },
    {
      label: t.supplierOutstanding,
      value: formatPkr(0),
      accent: 'text-red-600',
      icon: ReceiptText,
    },
  ];

  return (
    <div className="space-y-8">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-slate-900">
            {t.dashboardHeading}
          </h1>
          <p className="mt-1 text-sm text-slate-500">
            {state.shop.name} · PKR
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-3">
          <button
            type="button"
            onClick={onAddPhone}
            className="inline-flex min-h-[44px] items-center gap-2 rounded-xl bg-teal-700 px-5 py-2.5 text-sm font-semibold text-white transition-colors hover:bg-teal-800 whitespace-nowrap shrink-0"
          >
            <Smartphone className="h-4 w-4" />
            <span>{t.addPhone}</span>
          </button>
          <button
            type="button"
            onClick={onAddAccessory}
            className="inline-flex min-h-[44px] items-center gap-2 rounded-xl border border-slate-200 bg-white px-5 py-2.5 text-sm font-semibold text-slate-800 transition-colors hover:bg-slate-50 whitespace-nowrap shrink-0"
          >
            <Headphones className="h-4 w-4" />
            <span>{t.addAccessory}</span>
          </button>
        </div>
      </div>

      {/* KPI Grid */}
      <section className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {kpis.map((kpi) => {
          const Icon = kpi.icon;
          return (
            <div
              key={kpi.label}
              className="flex flex-col justify-between rounded-xl border border-slate-200 bg-white p-5"
            >
              <div className="flex items-center justify-between gap-3">
                <span className="text-sm font-medium text-slate-500">
                  {kpi.label}
                </span>
                <Icon className={`h-4 w-4 shrink-0 ${kpi.accent}`} />
              </div>
              <div
                className={`mt-4 font-mono text-2xl font-semibold tabular-nums ${kpi.accent}`}
              >
                {kpi.value}
              </div>
            </div>
          );
        })}
      </section>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
        {/* Category Stock Valuation Chart */}
        <section className="rounded-xl border border-slate-200 bg-white p-6 lg:col-span-7">
          <h2 className="text-base font-semibold text-slate-900">
            {t.stockByCategory}
          </h2>
          <div className="mt-5 space-y-4">
            {categoryBreakdown.length === 0 ? (
              <p className="text-sm text-slate-500">{t.emptyInventoryHint}</p>
            ) : (
              categoryBreakdown.map((item) => {
                const pct = Math.round((item.valuePkr / maxCategoryValue) * 100);
                return (
                  <div key={item.label} className="space-y-1.5">
                    <div className="flex items-center justify-between gap-4 text-sm">
                      <span className="font-medium text-slate-800">
                        {item.label}
                      </span>
                      <span className="font-mono font-medium text-slate-900 tabular-nums">
                        {formatPkr(item.valuePkr)}
                      </span>
                    </div>
                    <div className="h-2.5 w-full overflow-hidden rounded bg-slate-100">
                      <div
                        className="h-full rounded bg-teal-700 transition-all duration-200"
                        style={{ width: `${pct}%` }}
                      />
                    </div>
                  </div>
                );
              })
            )}
          </div>
        </section>

        {/* Low-Stock Alerts */}
        <section className="rounded-xl border border-slate-200 bg-white p-6 lg:col-span-5">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-semibold text-slate-900">
              {t.lowStockProducts}
            </h2>
            <span className="font-mono text-sm font-semibold text-slate-500 tabular-nums">
              {lowStockItems.length}
            </span>
          </div>

          <div className="mt-4 divide-y divide-slate-100">
            {lowStockItems.length === 0 ? (
              <p className="py-4 text-sm text-emerald-700">
                {t.allStockHealthy}
              </p>
            ) : (
              lowStockItems.map((item) => {
                const count = getInStockCount(item);
                const cat = state.categories.find(
                  (c) => c.id === item.categoryId,
                );
                const catName = cat
                  ? isUrdu && cat.nameUr
                    ? cat.nameUr
                    : cat.name
                  : '';
                return (
                  <button
                    key={item.id}
                    type="button"
                    onClick={() => onEditProduct(item)}
                    className="flex w-full items-center justify-between gap-3 py-3 text-start transition-colors hover:bg-slate-50"
                  >
                    <div className="min-w-0">
                      <div className="truncate text-sm font-medium text-slate-900">
                        {item.name}
                      </div>
                      <div className="text-xs text-slate-500">{catName}</div>
                    </div>
                    <div className="flex items-center gap-1.5 font-mono text-xs font-semibold text-red-600 tabular-nums shrink-0">
                      <AlertTriangle className="h-3.5 w-3.5" />
                      <span>
                        {count} {t.inStock}
                      </span>
                    </div>
                  </button>
                );
              })
            )}
          </div>
        </section>
      </div>

      {/* Recent Transactions */}
      <section className="rounded-xl border border-slate-200 bg-white p-6">
        <h2 className="text-base font-semibold text-slate-900">
          {t.recentTransactions}
        </h2>
        <div className="mt-3">
          <p className="text-sm font-medium text-slate-800">{t.noSalesToday}</p>
          <p className="mt-1 text-sm text-slate-500">{t.noSalesHint}</p>
        </div>
      </section>
    </div>
  );
}
