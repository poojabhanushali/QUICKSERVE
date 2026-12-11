import React, { Suspense, lazy, useState } from 'react';
import { QuickServeApp } from './components/QuickServeApp';

const SourceExplorerView = lazy(() =>
  import('./components/ProjectWorkspaceViews').then((m) => ({
    default: m.SourceExplorerView,
  })),
);

type WorkspaceTab = 'live_app' | 'source';

export default function App() {
  const [activeWorkspace, setActiveWorkspace] = useState<WorkspaceTab>('live_app');

  return (
    <div className="min-h-screen bg-[#F8FAFC] text-slate-900 flex flex-col">
      {/* Compact Workspace Bar with exactly two tabs: Live App and Source Files */}
      <header className="sticky top-0 z-40 bg-white/95 backdrop-blur border-b border-slate-200">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 h-12 flex items-center justify-between gap-6">
          <a
            href="#top"
            onClick={(e) => {
              e.preventDefault();
              setActiveWorkspace('live_app');
            }}
            className="text-base font-extrabold tracking-tight text-[#0F2547] whitespace-nowrap shrink-0 font-display"
          >
            QuickServe
          </a>

          <nav aria-label="Workspace tabs" className="flex items-center gap-6 text-sm font-medium text-slate-600">
            {(
              [
                { id: 'live_app', label: 'Live App' },
                { id: 'source', label: 'Source Files' },
              ] as const
            ).map((item) => (
              <button
                key={item.id}
                type="button"
                onClick={() => setActiveWorkspace(item.id)}
                className={`whitespace-nowrap shrink-0 py-1.5 border-b-2 transition-colors cursor-pointer ${
                  activeWorkspace === item.id
                    ? 'border-[#0F2547] text-[#0F2547] font-semibold'
                    : 'border-transparent hover:text-slate-900'
                }`}
              >
                {item.label}
              </button>
            ))}
          </nav>
        </div>
      </header>

      <main className="flex-1 flex flex-col">
        {activeWorkspace === 'live_app' ? (
          <QuickServeApp />
        ) : (
          <div className="max-w-7xl w-full mx-auto px-4 sm:px-6 py-6">
            <Suspense
              fallback={
                <div className="rounded-2xl border border-slate-200 bg-white p-8 text-sm text-slate-500">
                  Loading source files…
                </div>
              }
            >
              <SourceExplorerView />
            </Suspense>
          </div>
        )}
      </main>
    </div>
  );
}
