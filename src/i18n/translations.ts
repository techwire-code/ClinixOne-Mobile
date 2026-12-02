import { LocaleCode } from '../types/pos';

export interface Dictionary {
  appTitle: string;
  navDashboard: string;
  navProducts: string;
  navCategories: string;
  navSettings: string;
  navCode: string;
  addProduct: string;
  addPhone: string;
  addAccessory: string;
  dashboardHeading: string;
  todaysSales: string;
  todaysProfit: string;
  totalProducts: string;
  totalStockValue: string;
  customerOutstanding: string;
  supplierOutstanding: string;
  lowStockProducts: string;
  allStockHealthy: string;
  recentTransactions: string;
  noSalesToday: string;
  noSalesHint: string;
  stockByCategory: string;
  searchPlaceholder: string;
  filterAll: string;
  filterPhones: string;
  filterAccessories: string;
  filterLowStock: string;
  noProductsMatch: string;
  emptyInventoryHint: string;
  inStock: string;
  lowStock: string;
  editProduct: string;
  productTypePhone: string;
  productTypeAccessory: string;
  fieldCategory: string;
  fieldBrand: string;
  fieldModel: string;
  fieldProductName: string;
  fieldCondition: string;
  conditionNew: string;
  conditionUsed: string;
  conditionRefurbished: string;
  fieldPtaStatus: string;
  ptaApproved: string;
  ptaNonPta: string;
  ptaJvPatch: string;
  fieldRam: string;
  fieldStorage: string;
  fieldColor: string;
  fieldImei1: string;
  fieldImei2: string;
  fieldWarranty: string;
  fieldSku: string;
  fieldBarcode: string;
  fieldQuantity: string;
  fieldMinStock: string;
  fieldTrackImei: string;
  fieldPurchasePrice: string;
  fieldSellingPrice: string;
  estProfitPerUnit: string;
  saveProduct: string;
  updateProduct: string;
  archiveProduct: string;
  cancel: string;
  imeiValidationError: string;
  requiredValidationError: string;
  categoriesHeading: string;
  addCategory: string;
  categoryNameEn: string;
  categoryNameUr: string;
  categoryType: string;
  settingsHeading: string;
  languageSection: string;
  languageNote: string;
  shopIdentitySection: string;
  shopName: string;
  ownerName: string;
  contactPhone: string;
  shopAddress: string;
  uniqueShopId: string;
  saveShopProfile: string;
  savedNotice: string;
  resetDemoNotice: string;
  codeExplorerHeading: string;
  codeExplorerSubheading: string;
  androidCommandsTitle: string;
}

export const TRANSLATIONS: Record<LocaleCode, Dictionary> = {
  en: {
    appTitle: 'Mobile Shop POS',
    navDashboard: 'Dashboard',
    navProducts: 'Products',
    navCategories: 'Categories',
    navSettings: 'Settings',
    navCode: 'Flutter Files',
    addProduct: 'Add Product',
    addPhone: 'Add Mobile Phone',
    addAccessory: 'Add Accessory',
    dashboardHeading: 'Shop Overview',
    todaysSales: "Today's Sales",
    todaysProfit: "Today's Est. Profit",
    totalProducts: 'Total Products',
    totalStockValue: 'Total Stock Value',
    customerOutstanding: 'Customer Receivables',
    supplierOutstanding: 'Supplier Payables',
    lowStockProducts: 'Low-Stock Products',
    allStockHealthy: 'All products are above minimum stock levels.',
    recentTransactions: 'Recent Transactions',
    noSalesToday: 'No sales recorded today',
    noSalesHint:
      'Invoices completed in Stage 2 POS billing will appear here automatically.',
    stockByCategory: 'Stock Value by Category',
    searchPlaceholder: 'Search model, brand, SKU, barcode, or IMEI...',
    filterAll: 'All',
    filterPhones: 'Mobile Phones',
    filterAccessories: 'Accessories',
    filterLowStock: 'Low Stock',
    noProductsMatch: 'No products match your filter',
    emptyInventoryHint:
      'Add mobile phones with 15-digit IMEI tracking or accessories to build your catalog.',
    inStock: 'in stock',
    lowStock: 'Low Stock',
    editProduct: 'Edit Product',
    productTypePhone: 'Mobile Phone',
    productTypeAccessory: 'Accessory',
    fieldCategory: 'Category',
    fieldBrand: 'Brand',
    fieldModel: 'Model',
    fieldProductName: 'Product Name',
    fieldCondition: 'Condition',
    conditionNew: 'New',
    conditionUsed: 'Used',
    conditionRefurbished: 'Refurbished',
    fieldPtaStatus: 'PTA Status',
    ptaApproved: 'PTA Approved',
    ptaNonPta: 'Non-PTA',
    ptaJvPatch: 'JV / Patch',
    fieldRam: 'RAM',
    fieldStorage: 'Storage',
    fieldColor: 'Colour',
    fieldImei1: 'IMEI 1 (15 digits)',
    fieldImei2: 'IMEI 2 (Optional)',
    fieldWarranty: 'Warranty',
    fieldSku: 'SKU',
    fieldBarcode: 'Barcode',
    fieldQuantity: 'Opening Quantity',
    fieldMinStock: 'Minimum Stock Level',
    fieldTrackImei: 'Track Serial / IMEI (Optional)',
    fieldPurchasePrice: 'Purchase Price (PKR)',
    fieldSellingPrice: 'Selling Price (PKR)',
    estProfitPerUnit: 'Est. Profit per Unit',
    saveProduct: 'Save Product',
    updateProduct: 'Update Product',
    archiveProduct: 'Archive Product',
    cancel: 'Cancel',
    imeiValidationError: 'IMEI must be exactly 15 digits.',
    requiredValidationError: 'Please fill in all required fields.',
    categoriesHeading: 'Product Categories',
    addCategory: 'Add Category',
    categoryNameEn: 'Category Name (English)',
    categoryNameUr: 'Category Name (Urdu)',
    categoryType: 'Product Type',
    settingsHeading: 'Shop & App Settings',
    languageSection: 'Language & Direction',
    languageNote:
      'Switching language updates every screen and layout direction immediately without changing business records.',
    shopIdentitySection: 'Shop Identity',
    shopName: 'Shop Name',
    ownerName: 'Owner Name',
    contactPhone: 'Contact Phone',
    shopAddress: 'Shop Address',
    uniqueShopId: 'Unique Shop ID',
    saveShopProfile: 'Save Shop Profile',
    savedNotice: 'Changes saved to local storage.',
    resetDemoNotice: 'Reset Sample Inventory',
    codeExplorerHeading: 'Stage 1 Flutter Project Files',
    codeExplorerSubheading:
      'Complete Drift SQLite, Material 3, and English/Urdu RTL source files generated in mobile_shop_pos/.',
    androidCommandsTitle: 'Android Setup & Run Commands',
  },
  ur: {
    appTitle: 'موبائل شاپ پی او ایس',
    navDashboard: 'ڈیش بورڈ',
    navProducts: 'پراڈکٹس',
    navCategories: 'کیٹیگریز',
    navSettings: 'سیٹنگز',
    navCode: 'فلٹر فائلز',
    addProduct: 'نیا پراڈکٹ',
    addPhone: 'موبائل فون شامل کریں',
    addAccessory: 'ایسیسری شامل کریں',
    dashboardHeading: 'دکان کا خلاصہ',
    todaysSales: 'آج کی فروخت',
    todaysProfit: 'آج کا متوقع منافع',
    totalProducts: 'کل پراڈکٹس',
    totalStockValue: 'اسٹاک کی کل مالیت',
    customerOutstanding: 'گاہکوں کے ذمے بقایا',
    supplierOutstanding: 'سپلائرز کے واجبات',
    lowStockProducts: 'کم اسٹاک پراڈکٹس',
    allStockHealthy: 'تمام پراڈکٹس کا اسٹاک مقررہ حد سے زیادہ ہے۔',
    recentTransactions: 'حالیہ لین دین',
    noSalesToday: 'آج کوئی فروخت درج نہیں ہوئی',
    noSalesHint:
      'مرحلہ 2 میں پی او ایس بلنگ شروع ہونے کے بعد مکمل شدہ بل یہاں نظر آئیں گے۔',
    stockByCategory: 'کیٹیگری کے لحاظ سے اسٹاک مالیت',
    searchPlaceholder: 'ماڈل، برانڈ، ایس کے یو، بارکوڈ یا آئی ایم ای آئی تلاش کریں...',
    filterAll: 'تمام',
    filterPhones: 'موبائل فونز',
    filterAccessories: 'ایسیسریز',
    filterLowStock: 'کم اسٹاک',
    noProductsMatch: 'تلاش کے مطابق کوئی پراڈکٹ نہیں ملی',
    emptyInventoryHint:
      'کیٹلاگ بنانے کے لیے آئی ایم ای آئی والے موبائل فون یا ایسیسریز شامل کریں۔',
    inStock: 'دستیاب',
    lowStock: 'کم اسٹاک',
    editProduct: 'پراڈکٹ میں ترمیم',
    productTypePhone: 'موبائل فون',
    productTypeAccessory: 'ایسیسری',
    fieldCategory: 'کیٹیگری',
    fieldBrand: 'برانڈ',
    fieldModel: 'ماڈل',
    fieldProductName: 'پراڈکٹ کا نام',
    fieldCondition: 'حالت',
    conditionNew: 'نیا',
    conditionUsed: 'استعمال شدہ',
    conditionRefurbished: 'ری فر بیشڈ',
    fieldPtaStatus: 'پی ٹی اے اسٹیٹس',
    ptaApproved: 'پی ٹی اے منظور شدہ',
    ptaNonPta: 'نان پی ٹی اے',
    ptaJvPatch: 'جے وی / پیچ',
    fieldRam: 'ریم',
    fieldStorage: 'اسٹوریج',
    fieldColor: 'رنگ',
    fieldImei1: 'آئی ایم ای آئی 1 (15 ہندسے)',
    fieldImei2: 'آئی ایم ای آئی 2 (اختیاری)',
    fieldWarranty: 'وارنٹی',
    fieldSku: 'ایس کے یو کوڈ',
    fieldBarcode: 'بارکوڈ',
    fieldQuantity: 'موجودہ تعداد',
    fieldMinStock: 'کم از کم اسٹاک حد',
    fieldTrackImei: 'سیریل / آئی ایم ای آئی ٹریکنگ (اختیاری)',
    fieldPurchasePrice: 'قیمتِ خرید (روپے)',
    fieldSellingPrice: 'قیمتِ فروخت (روپے)',
    estProfitPerUnit: 'فی یونٹ متوقع منافع',
    saveProduct: 'پراڈکٹ محفوظ کریں',
    updateProduct: 'تبدیلیاں محفوظ کریں',
    archiveProduct: 'پراڈکٹ آرکائیو کریں',
    cancel: 'منسوخ کریں',
    imeiValidationError: 'آئی ایم ای آئی پورے 15 ہندسوں کا ہونا چاہیے۔',
    requiredValidationError: 'براہِ کرم تمام ضروری خانے پُر کریں۔',
    categoriesHeading: 'پراڈکٹ کیٹیگریز',
    addCategory: 'نئی کیٹیگری',
    categoryNameEn: 'کیٹیگری کا نام (انگریزی)',
    categoryNameUr: 'کیٹیگری کا نام (اردو)',
    categoryType: 'پراڈکٹ کی قسم',
    settingsHeading: 'دکان اور ایپ کی سیٹنگز',
    languageSection: 'زبان اور ترتیب',
    languageNote:
      'زبان تبدیل کرنے سے صرف مینو اور ترتیب بدلتی ہے، کاروباری ریکارڈ متاثر نہیں ہوتا۔',
    shopIdentitySection: 'دکان کی شناخت',
    shopName: 'دکان کا نام',
    ownerName: 'مالک کا نام',
    contactPhone: 'فون نمبر',
    shopAddress: 'دکان کا پتہ',
    uniqueShopId: 'منفرد شاپ آئی ڈی',
    saveShopProfile: 'دکان کی تفصیل محفوظ کریں',
    savedNotice: 'تبدیلیاں مقامی اسٹوریج میں محفوظ ہو گئیں۔',
    resetDemoNotice: 'نمونہ اسٹاک بحال کریں',
    codeExplorerHeading: 'مرحلہ 1 فلٹر پروجیکٹ فائلز',
    codeExplorerSubheading:
      'مکمل ڈرفٹ ایس کیو لائٹ، میٹریل 3 اور اردو آر ٹی ایل سورس فائلز mobile_shop_pos/ میں تیار کی گئی ہیں۔',
    androidCommandsTitle: 'اینڈرائیڈ پر چلانے کی کمانڈز',
  },
};

export function formatPkr(amount: number): string {
  const formatted = new Intl.NumberFormat('en-US').format(Math.abs(amount));
  return amount < 0 ? `-Rs ${formatted}` : `Rs ${formatted}`;
}
