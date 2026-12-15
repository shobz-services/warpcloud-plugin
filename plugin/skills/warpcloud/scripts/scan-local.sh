#!/bin/sh
# Lists what ties a project to this computer before it moves to WarpCloud:
# localhost addresses, .env files and the names they set, database and
# storage libraries, servers that listen on a port, and timers.
# Usage: scripts/scan-local.sh [project-folder]   (defaults to .)
# Prints names only, never secret values: .env files are listed by name and
# their lines are never printed.
set -u
dir=${1:-.}
skip='--exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=.next'

section() { printf '\n== %s\n' "$1"; }
# One line per hit, cut to 160 characters; generated and minified files skipped.
hits() { grep -rInE $skip --exclude='.env*' --exclude='*.min.js' --exclude='*.map' --exclude='*.gen.*' --exclude='*.lock' --exclude='package-lock.json' "$@" "$dir" 2>/dev/null | cut -c1-160 | head -40 || true; }

section "Local addresses (must become relative paths or the app's own address)"
hits 'localhost|127\.0\.0\.1|0\.0\.0\.0|ngrok|\.local:[0-9]'

section "Settings and secrets (.env names only)"
find "$dir" -name '.env*' -not -path '*/node_modules/*' -type f 2>/dev/null | while read -r f; do
  printf '%s: ' "$f"
  grep -E '^[A-Za-z_][A-Za-z0-9_]*=' "$f" | cut -d= -f1 | tr '\n' ' '
  printf '\n'
done
printf 'Read in code: '
grep -rhoE $skip 'process\.env\.[A-Z_][A-Z0-9_]*|import\.meta\.env\.[A-Z_][A-Z0-9_]*' "$dir" 2>/dev/null | sed -E 's/^(process|import\.meta)\.env\.//' | sort -u | tr '\n' ' '
printf '\n'

section "Database"
hits 'DATABASE_URL|from .pg.|require\(.pg.\)|postgres|prisma|drizzle|sequelize|typeorm|knex|mongoose|mongodb|better-sqlite3|sqlite3|\.db"|\.sqlite'

section "Files and uploads"
hits 'multer|formidable|fs\.writeFile|fs\.createWriteStream|uploads/|aws-sdk|@aws-sdk/client-s3|cloudinary'

section "Sign-in"
hits 'next-auth|@auth/|passport|clerk|supabase\.auth|firebase/auth|lucia|jsonwebtoken|express-session'

section "Servers that listen on a port"
hits '\.listen\(|createServer\(|app\.listen|Bun\.serve|Deno\.serve'

section "Timers and background jobs"
hits 'node-cron|cron\.schedule|setInterval\(|agenda|bull|bullmq'

section "Framework"
if [ -f "$dir/package.json" ]; then
  grep -oE '"(next|vite|astro|@remix-run/[a-z-]+|react-router|nuxt|@sveltejs/kit|express|hono|fastify|koa)"' "$dir/package.json" | sort -u | tr '\n' ' '
  printf '\n'
else
  echo "(no package.json)"
fi
