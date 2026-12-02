import { FormEvent, useState } from 'react';
import { RotateCcw } from 'lucide-react';
import { Dictionary } from '../i18n/translations';
import { LocaleCode, ShopProfile } from '../types/pos';

interface SettingsViewProps {
  shop: ShopProfile;
  locale: LocaleCode;
  t: Dictionary;
  onChangeLocale: (locale: LocaleCode) => void;
  onSaveShop: (profile: ShopProfile) => void;
  onResetSample: () => void;
}

export function SettingsView({
  shop,
  locale,
  t,
  onChangeLocale,
  onSaveShop,
  onResetSample,
}: SettingsViewProps) {
  const [name, setName] = useState(shop.name);
  const [ownerName, setOwnerName] = useState(shop.ownerName);
  const [phone, setPhone] = useState(shop.phone);
  const [address, setAddress] = useState(shop.address);
  const [savedMsg, setSavedMsg] = useState('');

  const handleSubmit = (e: FormEvent) => {
    e.preventDefault();
    if (!name.trim()) return;
    onSaveShop({
      ...shop,
      name: name.trim(),
      ownerName: ownerName.trim(),
      phone: phone.trim(),
      address: address.trim(),
    });
    setSavedMsg(t.savedNotice);
    setTimeout(() => setSavedMsg(''), 2500);
  };

  return (
    <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
      <section className="rounded-xl border border-slate-200 bg-white p-6 lg:col-span-5">
        <h2 className="text-base font-semibold text-slate-900">
          {t.languageSection}
        </h2>
        <div className="mt-4 grid grid-cols-2 gap-2 rounded-xl border border-slate-200 bg-slate-100 p-1">
          <button
            type="button"
            onClick={() => onChangeLocale('en')}
            className={`min-h-[42px] rounded-lg px-4 py-2 text-sm font-semibold transition-colors ${
              locale === 'en'
                ? 'bg-white text-slate-900 shadow-xs'
                : 'text-slate-600 hover:text-slate-900'
            }`}
          >
            English (LTR)
          </button>
          <button
            type="button"
            onClick={() => onChangeLocale('ur')}
            className={`min-h-[42px] rounded-lg px-4 py-2 text-sm font-semibold transition-colors ${
              locale === 'ur'
                ? 'bg-white text-slate-900 shadow-xs'
                : 'text-slate-600 hover:text-slate-900'
            }`}
          >
            اردو (RTL)
          </button>
        </div>
        <p className="mt-3 text-xs leading-relaxed text-slate-500">
          {t.languageNote}
        </p>

        <div className="mt-6 border-t border-slate-100 pt-5">
          <button
            type="button"
            onClick={onResetSample}
            className="inline-flex min-h-[42px] items-center gap-2 rounded-xl border border-slate-200 px-4 py-2 text-xs font-semibold text-slate-700 hover:bg-slate-50"
          >
            <RotateCcw className="h-3.5 w-3.5" />
            <span>{t.resetDemoNotice}</span>
          </button>
        </div>
      </section>

      <section className="rounded-xl border border-slate-200 bg-white p-6 lg:col-span-7">
        <h2 className="text-base font-semibold text-slate-900">
          {t.shopIdentitySection}
        </h2>
        <form onSubmit={handleSubmit} className="mt-4 space-y-4">
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            <div>
              <label className="mb-1 block text-xs font-semibold text-slate-700">
                {t.shopName}
              </label>
              <input
                type="text"
                value={name}
                onChange={(e) => setName(e.target.value)}
                className="h-11 w-full rounded-xl border border-slate-200 px-3 text-sm focus:border-teal-700 focus:outline-none"
              />
            </div>
            <div>
              <label className="mb-1 block text-xs font-semibold text-slate-700">
                {t.ownerName}
              </label>
              <input
                type="text"
                value={ownerName}
                onChange={(e) => setOwnerName(e.target.value)}
                className="h-11 w-full rounded-xl border border-slate-200 px-3 text-sm focus:border-teal-700 focus:outline-none"
              />
            </div>
          </div>

          <div>
            <label className="mb-1 block text-xs font-semibold text-slate-700">
              {t.contactPhone}
            </label>
            <input
              type="text"
              value={phone}
              onChange={(e) => setPhone(e.target.value)}
              className="h-11 w-full rounded-xl border border-slate-200 px-3 text-sm focus:border-teal-700 focus:outline-none"
            />
          </div>

          <div>
            <label className="mb-1 block text-xs font-semibold text-slate-700">
              {t.shopAddress}
            </label>
            <textarea
              rows={2}
              value={address}
              onChange={(e) => setAddress(e.target.value)}
              className="w-full rounded-xl border border-slate-200 p-3 text-sm focus:border-teal-700 focus:outline-none"
            />
          </div>

          <div className="flex flex-wrap items-center justify-between gap-2 rounded-xl border border-slate-200 bg-slate-50 px-4 py-3 text-xs text-slate-600">
            <span>{t.uniqueShopId}</span>
            <span className="font-mono text-slate-900">{shop.id}</span>
          </div>

          <div className="flex items-center justify-between gap-4">
            <span className="text-xs font-medium text-emerald-700">
              {savedMsg}
            </span>
            <button
              type="submit"
              className="min-h-[44px] rounded-xl bg-teal-700 px-6 py-2.5 text-sm font-semibold text-white hover:bg-teal-800"
            >
              {t.saveShopProfile}
            </button>
          </div>
        </form>
      </section>
    </div>
  );
}
