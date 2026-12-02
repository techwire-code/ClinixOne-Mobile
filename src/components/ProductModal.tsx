import { FormEvent, useState } from 'react';
import { Archive, Headphones, Smartphone, X } from 'lucide-react';
import { Dictionary, formatPkr } from '../i18n/translations';
import {
  CategoryRecord,
  ImeiRecord,
  PhoneCondition,
  ProductRecord,
  ProductType,
  PtaStatus,
} from '../types/pos';

export interface ProductFormPayload {
  existingProductId?: number;
  productType: ProductType;
  categoryId: number;
  brand: string;
  model: string;
  name: string;
  ram: string;
  storage: string;
  color: string;
  ptaStatus: PtaStatus;
  condition: PhoneCondition;
  warranty: string;
  sku: string;
  barcode: string;
  purchasePricePkr: number;
  sellingPricePkr: number;
  quantity: number;
  minStockLevel: number;
  trackImei: boolean;
  imei1: string;
  imei2: string;
}

interface ProductModalProps {
  t: Dictionary;
  isUrdu: boolean;
  categories: CategoryRecord[];
  initialType: ProductType;
  existingProduct?: ProductRecord;
  existingImeis?: ImeiRecord[];
  onClose: () => void;
  onSave: (payload: ProductFormPayload) => void;
  onArchive?: (productId: number) => void;
}

export function ProductModal({
  t,
  isUrdu,
  categories,
  initialType,
  existingProduct,
  existingImeis,
  onClose,
  onSave,
  onArchive,
}: ProductModalProps) {
  const isEditing = Boolean(existingProduct);
  const [productType, setProductType] = useState<ProductType>(
    existingProduct?.productType ?? initialType,
  );

  const defaultCat =
    existingProduct?.categoryId ??
    categories.find((c) => c.typeHint === productType || c.typeHint === 'both')
      ?.id ??
    categories[0]?.id ??
    1;

  const [categoryId, setCategoryId] = useState<number>(defaultCat);
  const [brand, setBrand] = useState(existingProduct?.brand ?? '');
  const [model, setModel] = useState(existingProduct?.model ?? '');
  const [name, setName] = useState(existingProduct?.name ?? '');
  const [condition, setCondition] = useState<PhoneCondition>(
    existingProduct?.condition ?? 'new',
  );
  const [ptaStatus, setPtaStatus] = useState<PtaStatus>(
    existingProduct?.ptaStatus ?? 'pta_approved',
  );
  const [ram, setRam] = useState(existingProduct?.ram ?? '');
  const [storage, setStorage] = useState(existingProduct?.storage ?? '');
  const [color, setColor] = useState(existingProduct?.color ?? '');
  const [warranty, setWarranty] = useState(
    existingProduct?.warranty ?? '12 Months Official',
  );
  const [imei1, setImei1] = useState(existingImeis?.[0]?.imei1 ?? '');
  const [imei2, setImei2] = useState(existingImeis?.[0]?.imei2 ?? '');
  const [sku, setSku] = useState(existingProduct?.sku ?? '');
  const [barcode, setBarcode] = useState(existingProduct?.barcode ?? '');
  const [quantity, setQuantity] = useState(
    String(existingProduct?.stockQuantity ?? 1),
  );
  const [minStockLevel, setMinStockLevel] = useState(
    String(existingProduct?.minStockLevel ?? 5),
  );
  const [trackImei, setTrackImei] = useState(
    existingProduct?.trackImei ?? false,
  );
  const [purchasePrice, setPurchasePrice] = useState(
    existingProduct ? String(existingProduct.purchasePricePkr) : '',
  );
  const [sellingPrice, setSellingPrice] = useState(
    existingProduct ? String(existingProduct.sellingPricePkr) : '',
  );
  const [error, setError] = useState('');

  const buyVal = Number(purchasePrice) || 0;
  const sellVal = Number(sellingPrice) || 0;
  const margin = sellVal - buyVal;

  const handleSubmit = (e: FormEvent) => {
    e.preventDefault();
    setError('');

    if (productType === 'phone') {
      if (!brand.trim() || !model.trim()) {
        setError(t.requiredValidationError);
        return;
      }
      if (!/^\d{15}$/.test(imei1.trim())) {
        setError(t.imeiValidationError);
        return;
      }
      if (imei2.trim() && !/^\d{15}$/.test(imei2.trim())) {
        setError(t.imeiValidationError);
        return;
      }
    } else {
      if (!name.trim()) {
        setError(t.requiredValidationError);
        return;
      }
    }

    if (sellVal <= 0 || buyVal < 0) {
      setError(t.requiredValidationError);
      return;
    }

    onSave({
      existingProductId: existingProduct?.id,
      productType,
      categoryId,
      brand: brand.trim(),
      model: model.trim(),
      name:
        productType === 'phone'
          ? `${brand.trim()} ${model.trim()}`.trim()
          : name.trim(),
      ram: ram.trim(),
      storage: storage.trim(),
      color: color.trim(),
      ptaStatus,
      condition,
      warranty: warranty.trim(),
      sku: sku.trim(),
      barcode: barcode.trim(),
      purchasePricePkr: Math.round(buyVal),
      sellingPricePkr: Math.round(sellVal),
      quantity: Math.max(0, parseInt(quantity, 10) || 0),
      minStockLevel: Math.max(0, parseInt(minStockLevel, 10) || 0),
      trackImei,
      imei1: imei1.trim(),
      imei2: imei2.trim(),
    });
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-900/45 p-4 backdrop-blur-xs">
      <div className="max-h-[90vh] w-full max-w-2xl overflow-y-auto rounded-2xl border border-slate-200 bg-white p-6">
        <div className="flex items-center justify-between gap-4 border-b border-slate-100 pb-4">
          <h2 className="text-lg font-bold text-slate-900">
            {isEditing ? t.editProduct : t.addProduct}
          </h2>
          <div className="flex items-center gap-2">
            {isEditing && existingProduct && onArchive && (
              <button
                type="button"
                onClick={() => onArchive(existingProduct.id)}
                className="inline-flex min-h-[40px] items-center gap-1.5 rounded-lg border border-red-200 px-3 py-1.5 text-xs font-semibold text-red-700 hover:bg-red-50"
              >
                <Archive className="h-3.5 w-3.5" />
                <span>{t.archiveProduct}</span>
              </button>
            )}
            <button
              type="button"
              onClick={onClose}
              aria-label={t.cancel}
              className="flex h-10 w-10 items-center justify-center rounded-lg text-slate-500 hover:bg-slate-100"
            >
              <X className="h-5 w-5" />
            </button>
          </div>
        </div>

        <form onSubmit={handleSubmit} className="mt-5 space-y-4">
          {!isEditing && (
            <div className="grid grid-cols-2 gap-2 rounded-xl border border-slate-200 bg-slate-100 p-1">
              <button
                type="button"
                onClick={() => {
                  setProductType('phone');
                  const match = categories.find(
                    (c) => c.typeHint === 'phone' || c.typeHint === 'both',
                  );
                  if (match) setCategoryId(match.id);
                }}
                className={`flex min-h-[42px] items-center justify-center gap-2 rounded-lg text-sm font-semibold transition-colors ${
                  productType === 'phone'
                    ? 'bg-white text-slate-900 shadow-xs'
                    : 'text-slate-600 hover:text-slate-900'
                }`}
              >
                <Smartphone className="h-4 w-4" />
                <span>{t.productTypePhone}</span>
              </button>
              <button
                type="button"
                onClick={() => {
                  setProductType('accessory');
                  const match = categories.find(
                    (c) => c.typeHint === 'accessory' || c.typeHint === 'both',
                  );
                  if (match) setCategoryId(match.id);
                }}
                className={`flex min-h-[42px] items-center justify-center gap-2 rounded-lg text-sm font-semibold transition-colors ${
                  productType === 'accessory'
                    ? 'bg-white text-slate-900 shadow-xs'
                    : 'text-slate-600 hover:text-slate-900'
                }`}
              >
                <Headphones className="h-4 w-4" />
                <span>{t.productTypeAccessory}</span>
              </button>
            </div>
          )}

          <div>
            <label className="mb-1 block text-xs font-semibold text-slate-700">
              {t.fieldCategory}
            </label>
            <select
              value={categoryId}
              onChange={(e) => setCategoryId(Number(e.target.value))}
              className="h-11 w-full rounded-xl border border-slate-200 bg-white px-3 text-sm text-slate-900 focus:border-teal-700 focus:outline-none"
            >
              {categories.map((cat) => (
                <option key={cat.id} value={cat.id}>
                  {isUrdu && cat.nameUr ? cat.nameUr : cat.name}
                </option>
              ))}
            </select>
          </div>

          {productType === 'phone' ? (
            <>
              <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">
                    {t.fieldBrand}
                  </label>
                  <input
                    type="text"
                    value={brand}
                    onChange={(e) => setBrand(e.target.value)}
                    placeholder="Samsung / Apple / Vivo"
                    className="h-11 w-full rounded-xl border border-slate-200 px-3 text-sm focus:border-teal-700 focus:outline-none"
                  />
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">
                    {t.fieldModel}
                  </label>
                  <input
                    type="text"
                    value={model}
                    onChange={(e) => setModel(e.target.value)}
                    placeholder="Galaxy A55 5G"
                    className="h-11 w-full rounded-xl border border-slate-200 px-3 text-sm focus:border-teal-700 focus:outline-none"
                  />
                </div>
              </div>

              <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">
                    {t.fieldCondition}
                  </label>
                  <select
                    value={condition}
                    onChange={(e) =>
                      setCondition(e.target.value as PhoneCondition)
                    }
                    className="h-11 w-full rounded-xl border border-slate-200 bg-white px-3 text-sm focus:border-teal-700 focus:outline-none"
                  >
                    <option value="new">{t.conditionNew}</option>
                    <option value="used">{t.conditionUsed}</option>
                    <option value="refurbished">
                      {t.conditionRefurbished}
                    </option>
                  </select>
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">
                    {t.fieldPtaStatus}
                  </label>
                  <select
                    value={ptaStatus}
                    onChange={(e) => setPtaStatus(e.target.value as PtaStatus)}
                    className="h-11 w-full rounded-xl border border-slate-200 bg-white px-3 text-sm focus:border-teal-700 focus:outline-none"
                  >
                    <option value="pta_approved">{t.ptaApproved}</option>
                    <option value="non_pta">{t.ptaNonPta}</option>
                    <option value="jv_patch">{t.ptaJvPatch}</option>
                  </select>
                </div>
              </div>

              <div className="grid grid-cols-3 gap-3">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">
                    {t.fieldRam}
                  </label>
                  <input
                    type="text"
                    value={ram}
                    onChange={(e) => setRam(e.target.value)}
                    placeholder="8 GB"
                    className="h-11 w-full rounded-xl border border-slate-200 px-3 text-sm focus:border-teal-700 focus:outline-none"
                  />
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">
                    {t.fieldStorage}
                  </label>
                  <input
                    type="text"
                    value={storage}
                    onChange={(e) => setStorage(e.target.value)}
                    placeholder="256 GB"
                    className="h-11 w-full rounded-xl border border-slate-200 px-3 text-sm focus:border-teal-700 focus:outline-none"
                  />
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">
                    {t.fieldColor}
                  </label>
                  <input
                    type="text"
                    value={color}
                    onChange={(e) => setColor(e.target.value)}
                    placeholder="Navy"
                    className="h-11 w-full rounded-xl border border-slate-200 px-3 text-sm focus:border-teal-700 focus:outline-none"
                  />
                </div>
              </div>

              <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">
                    {t.fieldImei1}
                  </label>
                  <input
                    type="text"
                    maxLength={15}
                    value={imei1}
                    onChange={(e) =>
                      setImei1(e.target.value.replace(/\D/g, ''))
                    }
                    placeholder="356938035643809"
                    className="h-11 w-full rounded-xl border border-slate-200 px-3 font-mono text-sm focus:border-teal-700 focus:outline-none"
                  />
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">
                    {t.fieldImei2}
                  </label>
                  <input
                    type="text"
                    maxLength={15}
                    value={imei2}
                    onChange={(e) =>
                      setImei2(e.target.value.replace(/\D/g, ''))
                    }
                    placeholder="Optional 15-digit IMEI 2"
                    className="h-11 w-full rounded-xl border border-slate-200 px-3 font-mono text-sm focus:border-teal-700 focus:outline-none"
                  />
                </div>
              </div>

              <div>
                <label className="mb-1 block text-xs font-semibold text-slate-700">
                  {t.fieldWarranty}
                </label>
                <input
                  type="text"
                  value={warranty}
                  onChange={(e) => setWarranty(e.target.value)}
                  className="h-11 w-full rounded-xl border border-slate-200 px-3 text-sm focus:border-teal-700 focus:outline-none"
                />
              </div>
            </>
          ) : (
            <>
              <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">
                    {t.fieldProductName}
                  </label>
                  <input
                    type="text"
                    value={name}
                    onChange={(e) => setName(e.target.value)}
                    placeholder="Anker 20W PD Charger"
                    className="h-11 w-full rounded-xl border border-slate-200 px-3 text-sm focus:border-teal-700 focus:outline-none"
                  />
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">
                    {t.fieldBrand}
                  </label>
                  <input
                    type="text"
                    value={brand}
                    onChange={(e) => setBrand(e.target.value)}
                    placeholder="Anker / Ronin / Baseus"
                    className="h-11 w-full rounded-xl border border-slate-200 px-3 text-sm focus:border-teal-700 focus:outline-none"
                  />
                </div>
              </div>

              <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">
                    {t.fieldSku}
                  </label>
                  <input
                    type="text"
                    value={sku}
                    onChange={(e) => setSku(e.target.value)}
                    placeholder="ANK-20W-PD"
                    className="h-11 w-full rounded-xl border border-slate-200 px-3 font-mono text-sm focus:border-teal-700 focus:outline-none"
                  />
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">
                    {t.fieldBarcode}
                  </label>
                  <input
                    type="text"
                    value={barcode}
                    onChange={(e) => setBarcode(e.target.value)}
                    placeholder="848061012345"
                    className="h-11 w-full rounded-xl border border-slate-200 px-3 font-mono text-sm focus:border-teal-700 focus:outline-none"
                  />
                </div>
              </div>

              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">
                    {t.fieldQuantity}
                  </label>
                  <input
                    type="number"
                    min={0}
                    value={quantity}
                    onChange={(e) => setQuantity(e.target.value)}
                    className="h-11 w-full rounded-xl border border-slate-200 px-3 font-mono text-sm focus:border-teal-700 focus:outline-none"
                  />
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">
                    {t.fieldMinStock}
                  </label>
                  <input
                    type="number"
                    min={0}
                    value={minStockLevel}
                    onChange={(e) => setMinStockLevel(e.target.value)}
                    className="h-11 w-full rounded-xl border border-slate-200 px-3 font-mono text-sm focus:border-teal-700 focus:outline-none"
                  />
                </div>
              </div>

              <label className="flex cursor-pointer items-center justify-between rounded-xl border border-slate-200 px-4 py-3">
                <span className="text-sm font-medium text-slate-800">
                  {t.fieldTrackImei}
                </span>
                <input
                  type="checkbox"
                  checked={trackImei}
                  onChange={(e) => setTrackImei(e.target.checked)}
                  className="h-4 w-4 accent-teal-700"
                />
              </label>

              {trackImei && (
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">
                    {t.fieldImei1}
                  </label>
                  <input
                    type="text"
                    maxLength={20}
                    value={imei1}
                    onChange={(e) =>
                      setImei1(e.target.value.replace(/\D/g, ''))
                    }
                    className="h-11 w-full rounded-xl border border-slate-200 px-3 font-mono text-sm focus:border-teal-700 focus:outline-none"
                  />
                </div>
              )}
            </>
          )}

          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            <div>
              <label className="mb-1 block text-xs font-semibold text-slate-700">
                {t.fieldPurchasePrice}
              </label>
              <input
                type="number"
                min={0}
                value={purchasePrice}
                onChange={(e) => setPurchasePrice(e.target.value)}
                placeholder="118000"
                className="h-11 w-full rounded-xl border border-slate-200 px-3 font-mono text-sm focus:border-teal-700 focus:outline-none"
              />
            </div>
            <div>
              <label className="mb-1 block text-xs font-semibold text-slate-700">
                {t.fieldSellingPrice}
              </label>
              <input
                type="number"
                min={1}
                value={sellingPrice}
                onChange={(e) => setSellingPrice(e.target.value)}
                placeholder="129500"
                className="h-11 w-full rounded-xl border border-slate-200 px-3 font-mono text-sm focus:border-teal-700 focus:outline-none"
              />
            </div>
          </div>

          <div className="flex items-center justify-between rounded-xl border border-slate-200 bg-slate-50 px-4 py-3">
            <span className="text-sm text-slate-600">{t.estProfitPerUnit}</span>
            <span
              className={`font-mono text-base font-semibold tabular-nums ${
                margin >= 0 ? 'text-emerald-600' : 'text-red-600'
              }`}
            >
              {formatPkr(margin)}
            </span>
          </div>

          {error && (
            <p className="text-sm font-medium text-red-600">{error}</p>
          )}

          <div className="flex items-center justify-end gap-3 pt-2">
            <button
              type="button"
              onClick={onClose}
              className="min-h-[44px] rounded-xl border border-slate-200 px-5 py-2.5 text-sm font-semibold text-slate-700 hover:bg-slate-50"
            >
              {t.cancel}
            </button>
            <button
              type="submit"
              className="min-h-[44px] rounded-xl bg-teal-700 px-6 py-2.5 text-sm font-semibold text-white hover:bg-teal-800"
            >
              {isEditing ? t.updateProduct : t.saveProduct}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
