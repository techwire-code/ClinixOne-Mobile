import { useState } from 'react';
import { Check, Copy, FileCode2, Terminal } from 'lucide-react';
import { Dictionary } from '../i18n/translations';

import pubspecYaml from '../../mobile_shop_pos/pubspec.yaml?raw';
import l10nYaml from '../../mobile_shop_pos/l10n.yaml?raw';
import mainDart from '../../mobile_shop_pos/lib/main.dart?raw';
import appDart from '../../mobile_shop_pos/lib/app.dart?raw';
import appThemeDart from '../../mobile_shop_pos/lib/core/theme/app_theme.dart?raw';
import appDatabaseDart from '../../mobile_shop_pos/lib/data/database/app_database.dart?raw';
import coreTablesDart from '../../mobile_shop_pos/lib/data/database/tables/core_tables.dart?raw';
import inventoryTablesDart from '../../mobile_shop_pos/lib/data/database/tables/inventory_tables.dart?raw';
import transactionTablesDart from '../../mobile_shop_pos/lib/data/database/tables/transaction_tables.dart?raw';
import operationsTablesDart from '../../mobile_shop_pos/lib/data/database/tables/operations_tables.dart?raw';
import productDaoDart from '../../mobile_shop_pos/lib/data/database/daos/product_dao.dart?raw';
import dashboardDaoDart from '../../mobile_shop_pos/lib/data/database/daos/dashboard_dao.dart?raw';
import productRepoDart from '../../mobile_shop_pos/lib/data/repositories/product_repository.dart?raw';
import dashboardScreenDart from '../../mobile_shop_pos/lib/features/dashboard/dashboard_screen.dart?raw';
import productListScreenDart from '../../mobile_shop_pos/lib/features/products/product_list_screen.dart?raw';
import addEditProductScreenDart from '../../mobile_shop_pos/lib/features/products/add_edit_product_screen.dart?raw';
import appEnArb from '../../mobile_shop_pos/lib/l10n/app_en.arb?raw';
import appUrArb from '../../mobile_shop_pos/lib/l10n/app_ur.arb?raw';

interface FileEntry {
  path: string;
  content: string;
}

const FLUTTER_FILES: FileEntry[] = [
  { path: 'mobile_shop_pos/pubspec.yaml', content: pubspecYaml },
  { path: 'mobile_shop_pos/l10n.yaml', content: l10nYaml },
  { path: 'mobile_shop_pos/lib/main.dart', content: mainDart },
  { path: 'mobile_shop_pos/lib/app.dart', content: appDart },
  { path: 'mobile_shop_pos/lib/core/theme/app_theme.dart', content: appThemeDart },
  { path: 'mobile_shop_pos/lib/data/database/app_database.dart', content: appDatabaseDart },
  { path: 'mobile_shop_pos/lib/data/database/tables/core_tables.dart', content: coreTablesDart },
  { path: 'mobile_shop_pos/lib/data/database/tables/inventory_tables.dart', content: inventoryTablesDart },
  { path: 'mobile_shop_pos/lib/data/database/tables/transaction_tables.dart', content: transactionTablesDart },
  { path: 'mobile_shop_pos/lib/data/database/tables/operations_tables.dart', content: operationsTablesDart },
  { path: 'mobile_shop_pos/lib/data/database/daos/product_dao.dart', content: productDaoDart },
  { path: 'mobile_shop_pos/lib/data/database/daos/dashboard_dao.dart', content: dashboardDaoDart },
  { path: 'mobile_shop_pos/lib/data/repositories/product_repository.dart', content: productRepoDart },
  { path: 'mobile_shop_pos/lib/features/dashboard/dashboard_screen.dart', content: dashboardScreenDart },
  { path: 'mobile_shop_pos/lib/features/products/product_list_screen.dart', content: productListScreenDart },
  { path: 'mobile_shop_pos/lib/features/products/add_edit_product_screen.dart', content: addEditProductScreenDart },
  { path: 'mobile_shop_pos/lib/l10n/app_en.arb', content: appEnArb },
  { path: 'mobile_shop_pos/lib/l10n/app_ur.arb', content: appUrArb },
];

const ANDROID_COMMANDS = `cd mobile_shop_pos
flutter create . --platforms=android --org com.mobileshoppos
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter run`;

export function FlutterExplorerView({ t }: { t: Dictionary }) {
  const [selectedPath, setSelectedPath] = useState(FLUTTER_FILES[0].path);
  const [copiedId, setCopiedId] = useState<string | null>(null);

  const selectedFile =
    FLUTTER_FILES.find((f) => f.path === selectedPath) ?? FLUTTER_FILES[0];

  const copyText = async (id: string, text: string) => {
    try {
      await navigator.clipboard.writeText(text);
      setCopiedId(id);
      setTimeout(() => setCopiedId(null), 1800);
    } catch {
      // Clipboard fallback ignored
    }
  };

  return (
    <div className="space-y-6" dir="ltr">
      <div className="flex flex-col gap-2">
        <h1 className="text-2xl font-bold tracking-tight text-slate-900">
          {t.codeExplorerHeading}
        </h1>
        <p className="text-sm text-slate-500">{t.codeExplorerSubheading}</p>
      </div>

      {/* Android Commands */}
      <section className="rounded-xl border border-slate-200 bg-white p-5">
        <div className="flex items-center justify-between gap-4">
          <div className="flex items-center gap-2 text-sm font-semibold text-slate-900">
            <Terminal className="h-4 w-4 text-teal-700" />
            <span>{t.androidCommandsTitle}</span>
          </div>
          <button
            type="button"
            onClick={() => copyText('commands', ANDROID_COMMANDS)}
            className="inline-flex min-h-[36px] items-center gap-1.5 rounded-lg border border-slate-200 px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50"
          >
            {copiedId === 'commands' ? (
              <Check className="h-3.5 w-3.5 text-emerald-600" />
            ) : (
              <Copy className="h-3.5 w-3.5" />
            )}
            <span>{copiedId === 'commands' ? 'Copied' : 'Copy Commands'}</span>
          </button>
        </div>
        <pre className="mt-3 overflow-x-auto rounded-lg bg-slate-900 p-4 font-mono text-xs leading-relaxed text-slate-100">
          {ANDROID_COMMANDS}
        </pre>
      </section>

      {/* File Tree + Source Viewer */}
      <div className="grid grid-cols-1 gap-4 lg:grid-cols-12">
        <aside className="rounded-xl border border-slate-200 bg-white p-3 lg:col-span-4">
          <div className="max-h-[560px] space-y-1 overflow-y-auto">
            {FLUTTER_FILES.map((file) => {
              const active = file.path === selectedFile.path;
              return (
                <button
                  key={file.path}
                  type="button"
                  onClick={() => setSelectedPath(file.path)}
                  className={`flex w-full items-center gap-2 rounded-lg px-3 py-2 text-start font-mono text-xs transition-colors ${
                    active
                      ? 'bg-teal-50 font-semibold text-teal-800'
                      : 'text-slate-600 hover:bg-slate-50 hover:text-slate-900'
                  }`}
                >
                  <FileCode2 className="h-3.5 w-3.5 shrink-0" />
                  <span className="truncate">{file.path}</span>
                </button>
              );
            })}
          </div>
        </aside>

        <section className="overflow-hidden rounded-xl border border-slate-200 bg-white lg:col-span-8">
          <div className="flex items-center justify-between gap-4 border-b border-slate-200 px-4 py-3">
            <span className="truncate font-mono text-xs font-semibold text-slate-800">
              {selectedFile.path}
            </span>
            <button
              type="button"
              onClick={() => copyText(selectedFile.path, selectedFile.content)}
              className="inline-flex min-h-[34px] items-center gap-1.5 rounded-lg border border-slate-200 px-3 py-1 text-xs font-semibold text-slate-700 hover:bg-slate-50 shrink-0"
            >
              {copiedId === selectedFile.path ? (
                <Check className="h-3.5 w-3.5 text-emerald-600" />
              ) : (
                <Copy className="h-3.5 w-3.5" />
              )}
              <span>
                {copiedId === selectedFile.path ? 'Copied' : 'Copy File'}
              </span>
            </button>
          </div>
          <pre className="max-h-[520px] overflow-auto bg-slate-950 p-4 font-mono text-xs leading-relaxed text-slate-100">
            {selectedFile.content}
          </pre>
        </section>
      </div>
    </div>
  );
}
