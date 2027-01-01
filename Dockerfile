# syntax=docker.io/docker/dockerfile:1

# Pin the December 2026 Node.js security release. The floating tag
# node:24-alpine can move and reuse a cached pre-patch layer.
# node:24.24.0-alpine was pushed 2026-12-16 (index digest
# sha256:deb5d6677935319519001805859a80efb24b45a7e9e291f574809f3b938eba6f).
# It includes Node.js 24.24.0 (2026-12-09 security release) and Alpine 3.25.
FROM node:24.24.0-alpine AS base

# This tag already includes libssl3/libcrypto3 3.5.10-r0 and zlib 1.4-r0,
# so the previous `apk upgrade` of those packages is unnecessary. That
# upgrade is also omitted because on this tag it pulls musl 1.2.6-r9
# (built 2026-12-30), which is younger than the 7-day rule.
# Pin busybox/ssl_client to 1.38.0-r13 (built 2026-12-17); the tag still
# ships 1.38.0-r9.
#
# The image ships npm 11.21.3 (published 2026-11-18), ip-address 10.7.5,
# and undici 6.29.1, so the previous npm@11.21.1 / ip-address@10.7.4 /
# undici@6.29.1 overlays are unnecessary and would downgrade packages.
# npm CLI still vendors glob 13.0.6 and minimatch 10.2.5. Overlay the
# smallest published fixes the callers accept:
# - glob 13.0.6 -> 14.0.2. glob 14 needs path-scurry ^3, so the hoisted
#   path-scurry 2.0.2 moves to 3.0.0.
# - minimatch 10.2.5 -> 11.0.23 (GHSA-69rp-mmxg-f33g and older minimatch
#   advisories). 11.0.25 is deferred: published 2026-12-25 22:29 CET.
#   minimatch 11.0.23 needs brace-expansion ^5.1.6 and
#   @isaacs/nonrecursive-glob-match 1.1.11.
# - postcss-selector-parser 7.1.6 -> 7.1.8 (GHSA-67xj-gfww-g738).
# These are npm CLI tooling, not on the request path. Call sites use the
# named glob() / minimatch() exports and Minimatch options that 11 still
# accepts.
RUN apk add --no-cache busybox=1.38.0-r13 busybox-binsh=1.38.0-r13 ssl_client=1.38.0-r13 \
 && npm pack glob@14.0.2 minimatch@11.0.23 path-scurry@3.0.0 brace-expansion@5.1.6 @isaacs/nonrecursive-glob-match@1.1.11 postcss-selector-parser@7.1.8 --pack-destination /tmp \
 && rm -rf /usr/local/lib/node_modules/npm/node_modules/glob \
 && mkdir -p /usr/local/lib/node_modules/npm/node_modules/glob \
 && tar -xzf /tmp/glob-14.0.2.tgz -C /usr/local/lib/node_modules/npm/node_modules/glob --strip-components=1 \
 && rm -rf /usr/local/lib/node_modules/npm/node_modules/minimatch \
 && mkdir -p /usr/local/lib/node_modules/npm/node_modules/minimatch \
 && tar -xzf /tmp/minimatch-11.0.23.tgz -C /usr/local/lib/node_modules/npm/node_modules/minimatch --strip-components=1 \
 && rm -rf /usr/local/lib/node_modules/npm/node_modules/path-scurry \
 && mkdir -p /usr/local/lib/node_modules/npm/node_modules/path-scurry \
 && tar -xzf /tmp/path-scurry-3.0.0.tgz -C /usr/local/lib/node_modules/npm/node_modules/path-scurry --strip-components=1 \
 && rm -rf /usr/local/lib/node_modules/npm/node_modules/brace-expansion \
 && mkdir -p /usr/local/lib/node_modules/npm/node_modules/brace-expansion \
 && tar -xzf /tmp/brace-expansion-5.1.6.tgz -C /usr/local/lib/node_modules/npm/node_modules/brace-expansion --strip-components=1 \
 && rm -rf /usr/local/lib/node_modules/npm/node_modules/@isaacs/nonrecursive-glob-match \
 && mkdir -p /usr/local/lib/node_modules/npm/node_modules/@isaacs/nonrecursive-glob-match \
 && tar -xzf /tmp/isaacs-nonrecursive-glob-match-1.1.11.tgz -C /usr/local/lib/node_modules/npm/node_modules/@isaacs/nonrecursive-glob-match --strip-components=1 \
 && rm -rf /usr/local/lib/node_modules/npm/node_modules/postcss-selector-parser \
 && mkdir -p /usr/local/lib/node_modules/npm/node_modules/postcss-selector-parser \
 && tar -xzf /tmp/postcss-selector-parser-7.1.8.tgz -C /usr/local/lib/node_modules/npm/node_modules/postcss-selector-parser --strip-components=1 \
 && rm -f /tmp/glob-14.0.2.tgz /tmp/minimatch-11.0.23.tgz /tmp/path-scurry-3.0.0.tgz /tmp/brace-expansion-5.1.6.tgz /tmp/isaacs-nonrecursive-glob-match-1.1.11.tgz /tmp/postcss-selector-parser-7.1.8.tgz \
 && node -e "const root='/usr/local/lib/node_modules/npm/node_modules'; const ver=p=>require(root+'/'+p+'/package.json').version; const gv=ver('glob'); const mv=ver('minimatch'); const pv=ver('path-scurry'); const bv=ver('brace-expansion'); const nv=ver('@isaacs/nonrecursive-glob-match'); const sv=ver('postcss-selector-parser'); const {globSync}=require(root+'/glob'); const {minimatch,Minimatch}=require(root+'/minimatch'); const parser=require(root+'/postcss-selector-parser'); const mm=new Minimatch('*.json',{dot:true,matchBase:true,flipNegate:true,nocase:true}); const files=globSync(root+'/glob/package.json'); if (gv!=='14.0.2'||mv!=='11.0.23'||pv!=='3.0.0'||bv!=='5.1.6'||nv!=='1.1.11'||sv!=='7.1.8'||typeof minimatch!=='function'||typeof parser!=='function'||!mm.match('package.json')||files.length!==1) { console.error('unexpected', {gv,mv,pv,bv,nv,sv,files}); process.exit(1); }" \
 && npm cache clean --force

# Install dependencies only when needed
FROM base AS deps
# Check https://github.com/nodejs/docker-node/tree/b4117f9333da4138b03a546ec926ef50a31506c3#nodealpine to understand why libc6-compat might be needed.
RUN apk add --no-cache libc6-compat
WORKDIR /app

# Install dependencies based on the preferred package manager
COPY package.json yarn.lock* package-lock.json* pnpm-lock.yaml* .npmrc* ./
RUN \
  if [ -f yarn.lock ]; then yarn --frozen-lockfile; \
  elif [ -f package-lock.json ]; then npm ci; \
  elif [ -f pnpm-lock.yaml ]; then corepack enable pnpm && pnpm i --frozen-lockfile; \
  else echo "Lockfile not found." && exit 1; \
  fi


# Rebuild the source code only when needed
FROM base AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Next.js collects completely anonymous telemetry data about general usage.
# Learn more here: https://nextjs.org/telemetry
# Uncomment the following line in case you want to disable telemetry during the build.
# ENV NEXT_TELEMETRY_DISABLED=1

RUN \
  if [ -f yarn.lock ]; then yarn run build; \
  elif [ -f package-lock.json ]; then npm run build; \
  elif [ -f pnpm-lock.yaml ]; then corepack enable pnpm && pnpm run build; \
  else echo "Lockfile not found." && exit 1; \
  fi

# Production image, copy all the files and run next
FROM base AS runner
WORKDIR /app

ENV NODE_ENV=production
# Uncomment the following line in case you want to disable telemetry during runtime.
# ENV NEXT_TELEMETRY_DISABLED=1

RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

COPY --from=builder /app/public ./public

# Automatically leverage output traces to reduce image size
# https://nextjs.org/docs/advanced-features/output-file-tracing
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

USER nextjs

EXPOSE 3000

ENV PORT=3000

# server.js is created by next build from the standalone output
# https://nextjs.org/docs/pages/api-reference/config/next-config-js/output
ENV HOSTNAME="0.0.0.0"
CMD ["node", "server.js"]
