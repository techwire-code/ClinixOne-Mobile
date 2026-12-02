import { PosStage1State } from '../types/pos';

const STORAGE_KEY = 'mobile_shop_pos_stage1_state_v1';

export function createInitialState(): PosStage1State {
  const shopId =
    typeof crypto !== 'undefined' && 'randomUUID' in crypto
      ? crypto.randomUUID()
      : '9c6d4e8a-2f10-4b88-9a43-81c5f9b2e101';

  const now = new Date().toISOString();

  return {
    shop: {
      id: shopId,
      name: 'Al-Madina Mobile Center',
      ownerName: 'Muhammad Bilal',
      phone: '0300-4128901',
      address: 'Shop 14, Ground Floor, Hall Road Mobile Market, Lahore',
      currencyCode: 'PKR',
    },
    locale: 'en',
    categories: [
      {
        id: 1,
        shopId,
        name: 'Smartphones',
        nameUr: 'اسمارٹ فونز',
        typeHint: 'phone',
      },
      {
        id: 2,
        shopId,
        name: 'Chargers & Cables',
        nameUr: 'چارجرز اور کیبلز',
        typeHint: 'accessory',
      },
      {
        id: 3,
        shopId,
        name: 'Handsfree & Earbuds',
        nameUr: 'ہینڈز فری اور ایئربڈز',
        typeHint: 'accessory',
      },
      {
        id: 4,
        shopId,
        name: 'Cases & Protectors',
        nameUr: 'کیس اور پروٹیکٹرز',
        typeHint: 'accessory',
      },
      {
        id: 5,
        shopId,
        name: 'Power Banks',
        nameUr: 'پاور بینکس',
        typeHint: 'accessory',
      },
    ],
    products: [
      {
        id: 101,
        shopId,
        categoryId: 1,
        productType: 'phone',
        name: 'Samsung Galaxy A55 5G',
        brand: 'Samsung',
        model: 'Galaxy A55 5G',
        ram: '8 GB',
        storage: '256 GB',
        color: 'Awesome Navy',
        ptaStatus: 'pta_approved',
        condition: 'new',
        warranty: '12 Months Official',
        sku: '',
        barcode: '',
        purchasePricePkr: 118000,
        sellingPricePkr: 129500,
        stockQuantity: 1,
        minStockLevel: 1,
        trackImei: true,
        isActive: true,
        updatedAt: now,
      },
      {
        id: 102,
        shopId,
        categoryId: 1,
        productType: 'phone',
        name: 'Apple iPhone 15 Pro',
        brand: 'Apple',
        model: 'iPhone 15 Pro',
        ram: '8 GB',
        storage: '256 GB',
        color: 'Natural Titanium',
        ptaStatus: 'non_pta',
        condition: 'used',
        warranty: '7 Days Checking',
        sku: '',
        barcode: '',
        purchasePricePkr: 245000,
        sellingPricePkr: 262000,
        stockQuantity: 1,
        minStockLevel: 1,
        trackImei: true,
        isActive: true,
        updatedAt: now,
      },
      {
        id: 103,
        shopId,
        categoryId: 2,
        productType: 'accessory',
        name: 'Anker 20W PD USB-C Charger',
        brand: 'Anker',
        model: '',
        ram: '',
        storage: '',
        color: '',
        ptaStatus: 'pta_approved',
        condition: 'new',
        warranty: '',
        sku: 'ANK-20W-PD',
        barcode: '848061012345',
        purchasePricePkr: 2400,
        sellingPricePkr: 3200,
        stockQuantity: 14,
        minStockLevel: 5,
        trackImei: false,
        isActive: true,
        updatedAt: now,
      },
      {
        id: 104,
        shopId,
        categoryId: 3,
        productType: 'accessory',
        name: 'Ronin R-7025 Wireless Earbuds',
        brand: 'Ronin',
        model: '',
        ram: '',
        storage: '',
        color: '',
        ptaStatus: 'pta_approved',
        condition: 'new',
        warranty: '',
        sku: 'RNN-7025',
        barcode: '896400112233',
        purchasePricePkr: 3600,
        sellingPricePkr: 4650,
        stockQuantity: 2,
        minStockLevel: 5,
        trackImei: false,
        isActive: true,
        updatedAt: now,
      },
    ],
    imeis: [
      {
        id: 201,
        shopId,
        productId: 101,
        imei1: '356938035643809',
        imei2: '356938035643817',
        status: 'in_stock',
        purchasePricePkr: 118000,
        sellingPricePkr: 129500,
      },
      {
        id: 202,
        shopId,
        productId: 102,
        imei1: '353915108472910',
        status: 'in_stock',
        purchasePricePkr: 245000,
        sellingPricePkr: 262000,
      },
    ],
    stockMovements: [],
    nextId: 300,
  };
}

export function loadState(): PosStage1State {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return createInitialState();
    const parsed = JSON.parse(raw) as PosStage1State;
    if (!parsed || !parsed.shop || !Array.isArray(parsed.products)) {
      return createInitialState();
    }
    return parsed;
  } catch {
    return createInitialState();
  }
}

export function saveState(state: PosStage1State): void {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  } catch {
    // Ignore storage quota issues in restricted browsers
  }
}
