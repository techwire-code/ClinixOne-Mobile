import { useState } from 'react';
import { Headphones, Plus, Search, Smartphone, X } from 'lucide-react';
import { Dictionary, formatPkr } from '../i18n/translations';
import { PosStage1State, ProductRecord } from '../types/pos';

type FilterMode = 'all' | 'phones' | 'accessories' | 'low_stock';

interface ProductsViewProps {
  state: PosStage1State;
  t: Dictionary;
  onAddProduct: () => void;
  onEditProduct: (product: ProductRecord) => void;
}

export function ProductsView({
  state,
  t,
  onAddProduct,
  onEditProduct,
}: ProductsViewProps) {
  const [query, setQuery] = useState('');
  const [filter, setFilter] = useState<FilterMode>('all');
  const isUrdu = state.locale === 'ur';

  const activeProducts = state.products.filter((p) => p.isActive);

  const getImeis = (productId: number) =>
    state.imeis.filter((i) => i.productId === productId && i.status === 'in_stock');

  const getInStockCount = (p: ProductRecord) =>
    p.productType === 'phone' ? getImeis(p.id).length : p.stockQuantity;

  const isLowStock = (p: ProductRecord) => {
    const count = getInStockCount(p);
    return p.productType === 'phone' ? count <= 1 : count <= p.minStockLevel;
  };

  const filtered = activeProducts.filter((p) => {
    if (filter === 'phones' && p.productType !== 'phone') return false;
    if (filter === 'accessories' && p.productType !== 'accessory') return false;
    if (filter === 'low_stock' && !isLowStock(p)) return false;

    const q = query.trim().toLowerCase();
    if (!q) return true;

    const matchesBasic =
      p.name.toLowerCase().includes(q) ||
      p.brand.toLowerCase().includes(q) ||
      p.model.toLowerCase().includes(q) ||
      p.sku.toLowerCase().includes(q) ||
      p.barcode.toLowerCase().includes(q);

    if (matchesBasic) return true;

    return getImeis(p.id).some(
      (i) =>
        i.imei1.toLowerCase().includes(q) ||
        (i.imei2?.toLowerCase().includes(q) ?? false),
    );
  });

  const ptaLabel = (code: ProductRecord['ptaStatus']) => {
    if (code === 'non_pta') return t.ptaNonPta;
    if (code === 'jv_patch') return t.ptaJvPatch;
    return t.ptaApproved;
  };

  const filterOptions: Array<{ id: FilterMode; label: string }> = [
    { id: 'all', label: t.filterAll },
    { id: 'phones', label: t.filterPhones },
    { id: 'accessories', label: t.filterAccessories },
    { id: 'low_stock', label: t.filterLowStock },
  ];

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between">
        <div className="relative flex-1">
          <Search className="pointer-events-none absolute top-1/2 start-3.5 h-4 w-4 -translate-y-1/2 text-slate-400" />
          <input
            type="text"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder={t.searchPlaceholder}
            className="h-12 w-full rounded-xl border border-slate-200 bg-white ps-10 pe-10 text-sm text-slate-900 placeholder:text-slate-400 focus:border-teal-700 focus:outline-none"
          />
          {query && (
            <button
              type="button"
              onClick={() => setQuery('')}
              aria-label="Clear search"
              className="absolute top-1/2 end-3 -translate-y-1/2 text-slate-400 hover:text-slate-700"
            >
              <X className="h-4 w-4" />
            </button>
          )}
        </div>

        <div className="flex flex-wrap items-center gap-1 rounded-xl border border-slate-200 bg-slate-100 p-1">
          {filterOptions.map((opt) => (
            <button
              key={opt.id}
              type="button"
              onClick={() => setFilter(opt.id)}
              className={`min-h-[38px] rounded-lg px-3.5 py-1.5 text-xs font-semibold transition-colors whitespace-nowrap shrink-0 ${
                filter === opt.id
                  ? 'bg-white text-slate-900 shadow-xs'
                  : 'text-slate-600 hover:text-slate-900'
              }`}
            >
              {opt.label}
            </button>
          ))}
        </div>
      </div>

      {filtered.length === 0 ? (
        <div className="rounded-xl border border-slate-200 bg-white px-6 py-12 text-center">
          <p className="text-base font-semibold text-slate-900">
            {t.noProductsMatch}
          </p>
          <p className="mx-auto mt-1 max-w-md text-sm text-slate-500">
            {t.emptyInventoryHint}
          </p>
          <button
            type="button"
            onClick={onAddProduct}
            className="mt-5 inline-flex min-h-[44px] items-center gap-2 rounded-xl bg-teal-700 px-5 py-2.5 text-sm font-semibold text-white hover:bg-teal-800"
          >
            <Plus className="h-4 w-4" />
            <span>{t.addProduct}</span>
          </button>
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
          {filtered.map((product) => {
            const cat = state.categories.find(
              (c) => c.id === product.categoryId,
            );
            const catLabel = cat
              ? isUrdu && cat.nameUr
                ? cat.nameUr
                : cat.name
              : '';
            const imeis = getImeis(product.id);
            const count = getInStockCount(product);
            const low = isLowStock(product);

            const metaParts = [
              catLabel,
              product.productType === 'phone' &&
              product.ram &&
              product.storage
                ? `${product.ram}/${product.storage}`
                : '',
              product.productType === 'phone' && product.color
                ? product.color
                : '',
              product.productType === 'phone'
                ? ptaLabel(product.ptaStatus)
                : '',
              product.productType === 'accessory' && product.sku
                ? `SKU ${product.sku}`
                : '',
            ].filter(Boolean);

            return (
              <button
                key={product.id}
                type="button"
                onClick={() => onEditProduct(product)}
                className="flex w-full items-start justify-between gap-4 rounded-xl border border-slate-200 bg-white p-5 text-start transition-colors hover:border-teal-600/50"
              >
                <div className="flex min-w-0 items-start gap-3.5">
                  <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-teal-50 text-teal-700">
                    {product.productType === 'phone' ? (
                      <Smartphone className="h-5 w-5" />
                    ) : (
                      <Headphones className="h-5 w-5" />
                    )}
                  </div>
                  <div className="min-w-0">
                    <div className="truncate text-base font-semibold text-slate-900">
                      {product.name}
                    </div>
                    <div className="mt-1 text-xs text-slate-500">
                      {metaParts.join(' · ')}
                    </div>
                    {imeis.length > 0 && (
                      <div className="mt-1.5 font-mono text-xs text-slate-500">
                        IMEI {imeis[0].imei1}
                      </div>
                    )}
                  </div>
                </div>

                <div className="shrink-0 text-end">
                  <div className="font-mono text-base font-semibold text-teal-700 tabular-nums">
                    {formatPkr(product.sellingPricePkr)}
                  </div>
                  <div
                    className={`mt-1 font-mono text-xs font-semibold tabular-nums ${
                      low ? 'text-red-600' : 'text-emerald-600'
                    }`}
                  >
                    {count} {t.inStock}
                  </div>
                </div>
              </button>
            );
          })}
        </div>
      )}
    </div>
  );
}
