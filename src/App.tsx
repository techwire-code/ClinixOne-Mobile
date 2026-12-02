import { useEffect, useState } from 'react';
import { Plus } from 'lucide-react';
import { CategoriesView } from './components/CategoriesView';
import { DashboardView } from './components/DashboardView';
import { FlutterExplorerView } from './components/FlutterExplorerView';
import { ProductFormPayload, ProductModal } from './components/ProductModal';
import { ProductsView } from './components/ProductsView';
import { SettingsView } from './components/SettingsView';
import { createInitialState, loadState, saveState } from './data/posStore';
import { TRANSLATIONS } from './i18n/translations';
import {
  CategoryRecord,
  LocaleCode,
  PosStage1State,
  ProductRecord,
  ProductType,
  ShopProfile,
} from './types/pos';

type ActiveTab = 'dashboard' | 'products' | 'categories' | 'settings' | 'code';

export default function App() {
  const [state, setState] = useState<PosStage1State>(() => loadState());
  const [activeTab, setActiveTab] = useState<ActiveTab>('dashboard');
  const [modalOpen, setModalOpen] = useState(false);
  const [modalInitialType, setModalInitialType] =
    useState<ProductType>('phone');
  const [editingProduct, setEditingProduct] = useState<
    ProductRecord | undefined
  >(undefined);

  useEffect(() => {
    saveState(state);
  }, [state]);

  const isUrdu = state.locale === 'ur';
  const t = TRANSLATIONS[state.locale];

  const openNewProduct = (type: ProductType) => {
    setEditingProduct(undefined);
    setModalInitialType(type);
    setModalOpen(true);
  };

  const openEditProduct = (product: ProductRecord) => {
    setEditingProduct(product);
    setModalInitialType(product.productType);
    setModalOpen(true);
  };

  const handleSaveProduct = (payload: ProductFormPayload) => {
    setState((prev) => {
      const now = new Date().toISOString();
      let nextId = prev.nextId;

      if (payload.existingProductId != null) {
        const updatedProducts = prev.products.map((p) =>
          p.id === payload.existingProductId
            ? {
                ...p,
                categoryId: payload.categoryId,
                brand: payload.brand,
                model: payload.model,
                name: payload.name,
                ram: payload.ram,
                storage: payload.storage,
                color: payload.color,
                ptaStatus: payload.ptaStatus,
                condition: payload.condition,
                warranty: payload.warranty,
                sku: payload.sku,
                barcode: payload.barcode,
                purchasePricePkr: payload.purchasePricePkr,
                sellingPricePkr: payload.sellingPricePkr,
                stockQuantity:
                  payload.productType === 'phone' ? 1 : payload.quantity,
                minStockLevel: payload.minStockLevel,
                trackImei: payload.trackImei,
                updatedAt: now,
              }
            : p,
        );

        let updatedImeis = prev.imeis;
        if (payload.productType === 'phone' && payload.imei1) {
          const existingIdx = prev.imeis.findIndex(
            (i) =>
              i.productId === payload.existingProductId &&
              i.status === 'in_stock',
          );
          if (existingIdx >= 0) {
            updatedImeis = prev.imeis.map((i, idx) =>
              idx === existingIdx
                ? {
                    ...i,
                    imei1: payload.imei1,
                    imei2: payload.imei2 || undefined,
                    purchasePricePkr: payload.purchasePricePkr,
                    sellingPricePkr: payload.sellingPricePkr,
                  }
                : i,
            );
          }
        }

        return {
          ...prev,
          products: updatedProducts,
          imeis: updatedImeis,
        };
      }

      const productId = nextId++;
      const newProduct: ProductRecord = {
        id: productId,
        shopId: prev.shop.id,
        categoryId: payload.categoryId,
        productType: payload.productType,
        name: payload.name,
        brand: payload.brand,
        model: payload.model,
        ram: payload.ram,
        storage: payload.storage,
        color: payload.color,
        ptaStatus: payload.ptaStatus,
        condition: payload.condition,
        warranty: payload.warranty,
        sku: payload.sku,
        barcode: payload.barcode,
        purchasePricePkr: payload.purchasePricePkr,
        sellingPricePkr: payload.sellingPricePkr,
        stockQuantity: payload.productType === 'phone' ? 1 : payload.quantity,
        minStockLevel: payload.minStockLevel,
        trackImei: payload.productType === 'phone' || payload.trackImei,
        isActive: true,
        updatedAt: now,
      };

      const addedImeis = [...prev.imeis];
      if (
        (payload.productType === 'phone' || payload.trackImei) &&
        payload.imei1
      ) {
        addedImeis.push({
          id: nextId++,
          shopId: prev.shop.id,
          productId,
          imei1: payload.imei1,
          imei2: payload.imei2 || undefined,
          status: 'in_stock',
          purchasePricePkr: payload.purchasePricePkr,
          sellingPricePkr: payload.sellingPricePkr,
        });
      }

      return {
        ...prev,
        nextId,
        products: [newProduct, ...prev.products],
        imeis: addedImeis,
      };
    });

    setModalOpen(false);
    setEditingProduct(undefined);
  };

  const handleArchiveProduct = (productId: number) => {
    setState((prev) => ({
      ...prev,
      products: prev.products.map((p) =>
        p.id === productId ? { ...p, isActive: false } : p,
      ),
    }));
    setModalOpen(false);
    setEditingProduct(undefined);
  };

  const handleCreateCategory = (
    name: string,
    nameUr: string,
    typeHint: CategoryRecord['typeHint'],
  ) => {
    setState((prev) => ({
      ...prev,
      nextId: prev.nextId + 1,
      categories: [
        ...prev.categories,
        {
          id: prev.nextId,
          shopId: prev.shop.id,
          name,
          nameUr,
          typeHint,
        },
      ],
    }));
  };

  const handleLocaleChange = (locale: LocaleCode) => {
    setState((prev) => ({ ...prev, locale }));
  };

  const handleSaveShop = (shop: ShopProfile) => {
    setState((prev) => ({ ...prev, shop }));
  };

  const handleResetSample = () => {
    setState(createInitialState());
  };

  const navItems: Array<{ id: ActiveTab; label: string }> = [
    { id: 'dashboard', label: t.navDashboard },
    { id: 'products', label: t.navProducts },
    { id: 'categories', label: t.navCategories },
    { id: 'settings', label: t.navSettings },
    { id: 'code', label: t.navCode },
  ];

  return (
    <div dir={isUrdu ? 'rtl' : 'ltr'} className="min-h-screen bg-[#f6f7f9] text-slate-900">
      {/* 3-Zone Top Bar Contract */}
      <header className="sticky top-0 z-30 border-b border-slate-200 bg-white">
        <div className="mx-auto flex max-w-6xl items-center justify-between gap-8 px-6 py-3.5">
          <button
            type="button"
            onClick={() => setActiveTab('dashboard')}
            className="text-lg font-bold tracking-tight text-slate-900 whitespace-nowrap shrink-0"
          >
            {t.appTitle}
          </button>

          <nav className="hidden items-center gap-6 md:flex">
            {navItems.map((item) => {
              const active = activeTab === item.id;
              return (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => setActiveTab(item.id)}
                  className={`border-b-2 py-1 text-sm font-medium transition-colors whitespace-nowrap shrink-0 ${
                    active
                      ? 'border-teal-700 text-slate-900'
                      : 'border-transparent text-slate-600 hover:text-slate-900'
                  }`}
                >
                  {item.label}
                </button>
              );
            })}
          </nav>

          <button
            type="button"
            onClick={() => openNewProduct('phone')}
            className="inline-flex min-h-[40px] items-center gap-1.5 rounded-xl bg-teal-700 px-4 py-2 text-xs font-semibold text-white transition-colors hover:bg-teal-800 whitespace-nowrap shrink-0"
          >
            <Plus className="h-4 w-4" />
            <span>{t.addProduct}</span>
          </button>
        </div>

        {/* Mobile navigation row */}
        <nav className="flex items-center gap-4 overflow-x-auto border-t border-slate-100 px-4 py-2 md:hidden">
          {navItems.map((item) => {
            const active = activeTab === item.id;
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => setActiveTab(item.id)}
                className={`border-b-2 py-1 text-xs font-semibold whitespace-nowrap shrink-0 ${
                  active
                    ? 'border-teal-700 text-slate-900'
                    : 'border-transparent text-slate-500'
                }`}
              >
                {item.label}
              </button>
            );
          })}
        </nav>
      </header>

      <main className="mx-auto max-w-6xl px-6 py-8">
        {activeTab === 'dashboard' && (
          <DashboardView
            state={state}
            t={t}
            onAddPhone={() => openNewProduct('phone')}
            onAddAccessory={() => openNewProduct('accessory')}
            onEditProduct={openEditProduct}
          />
        )}

        {activeTab === 'products' && (
          <ProductsView
            state={state}
            t={t}
            onAddProduct={() => openNewProduct('phone')}
            onEditProduct={openEditProduct}
          />
        )}

        {activeTab === 'categories' && (
          <CategoriesView
            categories={state.categories}
            isUrdu={isUrdu}
            t={t}
            onCreateCategory={handleCreateCategory}
          />
        )}

        {activeTab === 'settings' && (
          <SettingsView
            shop={state.shop}
            locale={state.locale}
            t={t}
            onChangeLocale={handleLocaleChange}
            onSaveShop={handleSaveShop}
            onResetSample={handleResetSample}
          />
        )}

        {activeTab === 'code' && <FlutterExplorerView t={t} />}
      </main>

      {modalOpen && (
        <ProductModal
          t={t}
          isUrdu={isUrdu}
          categories={state.categories}
          initialType={modalInitialType}
          existingProduct={editingProduct}
          existingImeis={
            editingProduct
              ? state.imeis.filter(
                  (i) =>
                    i.productId === editingProduct.id &&
                    i.status === 'in_stock',
                )
              : undefined
          }
          onClose={() => {
            setModalOpen(false);
            setEditingProduct(undefined);
          }}
          onSave={handleSaveProduct}
          onArchive={handleArchiveProduct}
        />
      )}
    </div>
  );
}
