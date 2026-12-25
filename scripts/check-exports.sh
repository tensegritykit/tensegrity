#!/usr/bin/env bash
# Packs every package, installs the tarballs into a throwaway consumer project,
# then type-checks and runs an import of each one. This tests what npm users get
# (the `files` and `exports` fields), not the workspace symlinks.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

pnpm -C "$root" build

mkdir -p "$tmp/tarballs" "$tmp/consumer"
packages=()
for dir in "$root"/packages/*/; do
  name="$(node -p "require('$dir/package.json').name")"
  packages+=("$name")
  pnpm -C "$dir" pack --pack-destination "$tmp/tarballs" >/dev/null
done

# Test files must never be published.
for tgz in "$tmp"/tarballs/*.tgz; do
  if tar -tzf "$tgz" | grep -q '\.test\.'; then
    echo "check-exports: $(basename "$tgz") contains test files" >&2
    exit 1
  fi
done

cd "$tmp/consumer"
deps=""
for tgz in "$tmp"/tarballs/*.tgz; do
  base="$(basename "$tgz" .tgz)"          # e.g. tensegritykit-core-0.0.0
  name="@tensegritykit/$(echo "$base" | sed -E 's/^tensegritykit-(.*)-[0-9]+\.[0-9]+\.[0-9]+.*$/\1/')"
  deps+="\"$name\": \"file:$tgz\","
done
# Point every @tensegritykit dependency at its local tarball, including
# transitive workspace:* dependencies rewritten by `pnpm pack`.
cat > package.json <<EOF
{
  "name": "consumer",
  "private": true,
  "type": "module",
  "dependencies": { ${deps%,} },
  "overrides": { ${deps%,} }
}
EOF

cat > tsconfig.json <<'EOF'
{
  "compilerOptions": {
    "target": "ES2023",
    "module": "NodeNext",
    "moduleResolution": "NodeNext",
    "strict": true,
    "noEmit": true
  },
  "include": ["index.ts"]
}
EOF

: > index.ts
i=0
for name in "${packages[@]}"; do
  echo "import * as p$i from \"$name\";" >> index.ts
  echo "console.log(\"ok $name\", Object.keys(p$i));" >> index.ts
  i=$((i + 1))
done
cp index.ts index.mjs

npm install --silent --no-audit --no-fund
"$root/node_modules/.bin/tsc" -p .
node index.mjs
echo "check-exports: all packages import cleanly with types"
