# Migration to Cloudflare Pages with Functions

## What Changed

**Before:** Separate Worker deployment (served only `/api/*`, returned 404 on root)  
**After:** Cloudflare Pages with Functions (serves both frontend AND API)

## Architecture

```
┌─────────────────────────────────────┐
│     Cloudflare Pages                │
├─────────────────────────────────────┤
│  Frontend (/)                       │
│  └─ Vite-built React SPA            │
│                                     │
│  API (/api/*)                       │
│  └─ Pages Functions                 │
│     ├─ /api/health                  │
│     ├─ /api/destinations            │
│     └─ /api/destinations/:id        │
│                                     │
│  Bindings: D1 (DB) + R2 (PHOTOS)    │
└─────────────────────────────────────┘
```

## Benefits

✅ **Single deployment** - Frontend and API together  
✅ **No 404 on root** - Pages serves the React app automatically  
✅ **No CORS issues** - Same origin for frontend and API  
✅ **Simpler dev workflow** - One Pages dev server instead of two processes  
✅ **Better DX** - Functions get bindings automatically

## File Structure

```
functions/
├── api/
│   ├── health.ts                    → GET /api/health
│   └── destinations/
│       ├── index.ts                 → GET /api/destinations
│       └── [id].ts                  → GET /api/destinations/:id
└── types.d.ts
```

## Development

```bash
# Install dependencies
npm install

# Run local dev (frontend on :5173, functions on :8788)
npm run dev

# Build for production
npm run build

# Deploy to Cloudflare Pages
npm run deploy
```

## Production Setup

The site is already deployed. See the [Deployment Guide](./docs/DEPLOYMENT.md).

## What Happened to the Worker?

The old `worker/` directory has been removed. The API logic lives in Pages Functions in `functions/api/`.

## Pages Functions vs Workers

| Feature | Pages Functions | Workers |
|---------|----------------|---------|
| Static files | ✅ Automatic | ❌ Manual (R2/KV) |
| Routing | ✅ File-based | ⚠️ Manual router |
| Bindings | ✅ Auto-inherited | ⚠️ Manual config |
| Use case | SPA + API | API-only services |

For this stack (Vite + React + D1), **Pages with Functions is the better choice**.

## Troubleshooting

### 404 on API routes in production
- Check that bindings are configured in the Cloudflare dashboard (Pages > Settings > Functions)
- Verify D1 database exists and migrations have run
- Check deployment logs for errors

### Functions not working locally
- Make sure you built the frontend: `npm run build`
- Verify wrangler.toml has the correct local bindings
- Check that `dist/` directory exists

### CORS errors
- Should not happen with Pages (same origin)
- If you still see CORS errors, check that your frontend is fetching from relative URLs (`/api/...` not `http://localhost:8787/api/...`)
