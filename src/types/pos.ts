export type ProductType = 'phone' | 'accessory';
export type PhoneCondition = 'new' | 'used' | 'refurbished';
export type PtaStatus = 'pta_approved' | 'non_pta' | 'jv_patch';
export type LocaleCode = 'en' | 'ur';

export interface ShopProfile {
  id: string;
  name: string;
  ownerName: string;
  phone: string;
  address: string;
  currencyCode: 'PKR';
}

export interface CategoryRecord {
  id: number;
  shopId: string;
  name: string;
  nameUr: string;
  typeHint: 'phone' | 'accessory' | 'both';
}

export interface ImeiRecord {
  id: number;
  shopId: string;
  productId: number;
  imei1: string;
  imei2?: string;
  status: 'in_stock' | 'sold' | 'returned' | 'damaged';
  purchasePricePkr: number;
  sellingPricePkr: number;
}

export interface ProductRecord {
  id: number;
  shopId: string;
  categoryId: number;
  productType: ProductType;
  name: string;
  brand: string;
  model: string;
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
  stockQuantity: number;
  minStockLevel: number;
  trackImei: boolean;
  isActive: boolean;
  updatedAt: string;
}

export interface StockMovementRecord {
  id: number;
  shopId: string;
  productId: number;
  movementType: 'opening_stock' | 'adjustment_in' | 'adjustment_out';
  quantityDelta: number;
  note: string;
  createdAt: string;
}

export interface PosStage1State {
  shop: ShopProfile;
  locale: LocaleCode;
  categories: CategoryRecord[];
  products: ProductRecord[];
  imeis: ImeiRecord[];
  stockMovements: StockMovementRecord[];
  nextId: number;
}
