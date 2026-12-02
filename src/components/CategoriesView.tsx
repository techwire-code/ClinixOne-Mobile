import { FormEvent, useState } from 'react';
import { FolderTree, Plus } from 'lucide-react';
import { Dictionary } from '../i18n/translations';
import { CategoryRecord } from '../types/pos';

interface CategoriesViewProps {
  categories: CategoryRecord[];
  isUrdu: boolean;
  t: Dictionary;
  onCreateCategory: (
    name: string,
    nameUr: string,
    typeHint: CategoryRecord['typeHint'],
  ) => void;
}

export function CategoriesView({
  categories,
  isUrdu,
  t,
  onCreateCategory,
}: CategoriesViewProps) {
  const [name, setName] = useState('');
  const [nameUr, setNameUr] = useState('');
  const [typeHint, setTypeHint] = useState<CategoryRecord['typeHint']>('both');

  const handleSubmit = (e: FormEvent) => {
    e.preventDefault();
    if (!name.trim()) return;
    onCreateCategory(name.trim(), nameUr.trim(), typeHint);
    setName('');
    setNameUr('');
  };

  return (
    <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
      <section className="rounded-xl border border-slate-200 bg-white p-6 lg:col-span-5">
        <h2 className="text-base font-semibold text-slate-900">
          {t.addCategory}
        </h2>
        <form onSubmit={handleSubmit} className="mt-4 space-y-4">
          <div>
            <label className="mb-1 block text-xs font-semibold text-slate-700">
              {t.categoryNameEn}
            </label>
            <input
              type="text"
              value={name}
              onChange={(e) => setName(e.target.value)}
              placeholder="Smartwatches"
              className="h-11 w-full rounded-xl border border-slate-200 px-3 text-sm focus:border-teal-700 focus:outline-none"
            />
          </div>
          <div>
            <label className="mb-1 block text-xs font-semibold text-slate-700">
              {t.categoryNameUr}
            </label>
            <input
              type="text"
              dir="rtl"
              value={nameUr}
              onChange={(e) => setNameUr(e.target.value)}
              placeholder="اسمارٹ واچز"
              className="h-11 w-full rounded-xl border border-slate-200 px-3 text-sm focus:border-teal-700 focus:outline-none"
            />
          </div>
          <div>
            <label className="mb-1 block text-xs font-semibold text-slate-700">
              {t.categoryType}
            </label>
            <select
              value={typeHint}
              onChange={(e) =>
                setTypeHint(e.target.value as CategoryRecord['typeHint'])
              }
              className="h-11 w-full rounded-xl border border-slate-200 bg-white px-3 text-sm focus:border-teal-700 focus:outline-none"
            >
              <option value="both">{t.filterAll}</option>
              <option value="phone">{t.productTypePhone}</option>
              <option value="accessory">{t.productTypeAccessory}</option>
            </select>
          </div>
          <button
            type="submit"
            className="inline-flex min-h-[44px] w-full items-center justify-center gap-2 rounded-xl bg-teal-700 px-5 py-2.5 text-sm font-semibold text-white hover:bg-teal-800"
          >
            <Plus className="h-4 w-4" />
            <span>{t.addCategory}</span>
          </button>
        </form>
      </section>

      <section className="rounded-xl border border-slate-200 bg-white p-6 lg:col-span-7">
        <h2 className="text-base font-semibold text-slate-900">
          {t.categoriesHeading}
        </h2>
        <div className="mt-4 divide-y divide-slate-100">
          {categories.map((cat) => (
            <div
              key={cat.id}
              className="flex items-center justify-between gap-4 py-3.5"
            >
              <div className="flex items-center gap-3">
                <FolderTree className="h-4 w-4 text-teal-700" />
                <div>
                  <div className="text-sm font-semibold text-slate-900">
                    {isUrdu && cat.nameUr ? cat.nameUr : cat.name}
                  </div>
                  {cat.nameUr && !isUrdu && (
                    <div className="text-xs text-slate-500">{cat.nameUr}</div>
                  )}
                </div>
              </div>
              <span className="text-xs font-medium text-slate-500">
                {cat.typeHint === 'phone'
                  ? t.productTypePhone
                  : cat.typeHint === 'accessory'
                    ? t.productTypeAccessory
                    : t.filterAll}
              </span>
            </div>
          ))}
        </div>
      </section>
    </div>
  );
}
