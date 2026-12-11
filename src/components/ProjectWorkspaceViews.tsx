import React, { useMemo, useState } from 'react';
import { Check, Copy, FileCode2 } from 'lucide-react';
import { ProjectFileEntry, getFlutterTextFiles } from '../data/flutterProjectBundle';

export const SourceExplorerView: React.FC = () => {
  const files = useMemo(() => getFlutterTextFiles(), []);
  const [filter, setFilter] = useState<'all' | ProjectFileEntry['category']>('all');
  const [selectedPath, setSelectedPath] = useState<string>(
    () => files.find((f) => f.path === 'lib/main.dart')?.path ?? files[0]?.path ?? '',
  );
  const [copied, setCopied] = useState(false);

  const visibleFiles = files.filter((f) => filter === 'all' || f.category === filter);
  const activeFile = files.find((f) => f.path === selectedPath) ?? visibleFiles[0];

  const handleCopy = async () => {
    if (!activeFile) return;
    try {
      await navigator.clipboard.writeText(activeFile.content);
      setCopied(true);
      setTimeout(() => setCopied(false), 1800);
    } catch {
      // ignore clipboard errors
    }
  };

  return (
    <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
      <div className="lg:col-span-4 rounded-2xl bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-800 overflow-hidden">
        <div className="p-4 border-b border-slate-200 dark:border-slate-800 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-sm font-bold">Flutter Project Tree</h2>
            <span className="text-xs text-slate-500 tabular-nums">{files.length} files</span>
          </div>
          <div className="flex flex-wrap gap-1.5">
            {(
              [
                { id: 'all', label: 'All' },
                { id: 'dart', label: 'lib/' },
                { id: 'test', label: 'Tests' },
                { id: 'config', label: 'Android & Config' },
                { id: 'docs', label: 'Docs' },
              ] as const
            ).map((tab) => (
              <button
                key={tab.id}
                type="button"
                onClick={() => setFilter(tab.id)}
                className={`px-2.5 py-1 rounded-md text-xs font-medium cursor-pointer ${
                  filter === tab.id
                    ? 'bg-slate-900 dark:bg-blue-600 text-white'
                    : 'bg-slate-100 dark:bg-slate-800 text-slate-600 dark:text-slate-300'
                }`}
              >
                {tab.label}
              </button>
            ))}
          </div>
        </div>

        <div className="max-h-[600px] overflow-y-auto divide-y divide-slate-100 dark:divide-slate-800">
          {visibleFiles.map((file) => (
            <button
              key={file.path}
              type="button"
              onClick={() => setSelectedPath(file.path)}
              className={`w-full text-left px-4 py-2.5 text-xs font-mono flex items-center gap-2 transition-colors cursor-pointer ${
                activeFile?.path === file.path
                  ? 'bg-blue-50 dark:bg-slate-800 text-[#0F2547] dark:text-blue-300 font-semibold'
                  : 'text-slate-600 dark:text-slate-300 hover:bg-slate-50 dark:hover:bg-slate-800/50'
              }`}
            >
              <FileCode2 className="w-3.5 h-3.5 shrink-0 opacity-70" />
              <span className="truncate">{file.path}</span>
            </button>
          ))}
        </div>
      </div>

      <div className="lg:col-span-8 rounded-2xl bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-800 overflow-hidden">
        {activeFile && (
          <>
            <div className="px-5 py-3.5 border-b border-slate-200 dark:border-slate-800 flex items-center justify-between gap-4">
              <span className="font-mono text-xs font-semibold truncate">
                quickserve_flutter/{activeFile.path}
              </span>
              <button
                type="button"
                onClick={handleCopy}
                className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg border border-slate-200 dark:border-slate-700 text-xs font-semibold hover:bg-slate-50 dark:hover:bg-slate-800 shrink-0 cursor-pointer"
              >
                {copied ? <Check className="w-3.5 h-3.5 text-emerald-600" /> : <Copy className="w-3.5 h-3.5" />}
                {copied ? 'Copied' : 'Copy File'}
              </button>
            </div>
            <pre className="p-5 text-xs font-mono leading-relaxed overflow-x-auto max-h-[620px] overflow-y-auto text-slate-800 dark:text-slate-200 bg-slate-50/70 dark:bg-slate-950/60">
              <code>{activeFile.content}</code>
            </pre>
          </>
        )}
      </div>
    </div>
  );
};
