const textModules = import.meta.glob<string>(
  '../../quickserve_flutter/**/*.{dart,yaml,md,xml,kts,properties}',
  {
    query: '?raw',
    import: 'default',
    eager: true,
  },
);

import gitignoreRaw from '../../quickserve_flutter/.gitignore?raw';

export interface ProjectFileEntry {
  path: string;
  content: string;
  category: 'dart' | 'test' | 'docs' | 'config';
}

function classifyPath(path: string): ProjectFileEntry['category'] {
  if (path.endsWith('.md')) return 'docs';
  if (path.startsWith('test/') || path.startsWith('integration_test/')) return 'test';
  if (path.endsWith('.dart')) return 'dart';
  return 'config';
}

export function getFlutterTextFiles(): ProjectFileEntry[] {
  const entries: ProjectFileEntry[] = [
    {
      path: '.gitignore',
      content: gitignoreRaw,
      category: 'config',
    },
  ];

  for (const [rawKey, content] of Object.entries(textModules)) {
    const marker = 'quickserve_flutter/';
    const idx = rawKey.indexOf(marker);
    const relativePath = idx >= 0 ? rawKey.slice(idx + marker.length) : rawKey;
    entries.push({
      path: relativePath,
      content,
      category: classifyPath(relativePath),
    });
  }

  return entries.sort((a, b) => a.path.localeCompare(b.path));
}
