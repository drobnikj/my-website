# My Website

Personal travel photography website with dynamic photo management powered by Cloudflare Workers, D1 database, and R2 storage.

**Live:** https://drobnik.dev (Cloudflare Pages address: https://my-website-28k.pages.dev)

## Architecture

- **Frontend:** React + TypeScript + Vite
- **Backend:** Cloudflare Pages Functions (TypeScript)
- **Database:** Cloudflare D1 (SQLite)
- **Storage:** Cloudflare R2 (object storage for photos)
- **Deployment:** Cloudflare Pages (unified frontend + API)

## Documentation

- 📘 **[Testing Guide](./docs/TESTING.md)** — How to run and write tests
- 🚀 **[Deployment Guide](./docs/DEPLOYMENT.md)** — Deployment procedures and CI/CD
- 🔄 **[Rollback Plan](./docs/ROLLBACK_PLAN.md)** — Emergency rollback procedures
- 🔐 **[Admin API](./ADMIN_API.md)** — Admin endpoints documentation

## Local Development

### Prerequisites

- Node.js 18+ and npm
- Cloudflare account (for production deployment)

### Setup

1. **Install dependencies:**

   ```bash
   npm install
   ```

2. **Initialize local D1 database:**

   ```bash
   npm run db:migrate:local
   ```

   This creates the local SQLite database with the `destinations` and `photos` tables.

3. **Seed the database with test data:**

   ```bash
   npm run db:seed:local
   ```

   **⚠️  WARNING: DESTRUCTIVE OPERATION**  
   This script executes `DELETE FROM photos; DELETE FROM destinations;` before inserting seed data.  
   **All existing data in the database will be permanently deleted.**  
   Only run this on a fresh database or when you intentionally want to reset all data.

   The script populates the database with data from `src/data/travels.ts`.

4. **Run the development servers:**

   ```bash
   npm run dev
   ```

   This starts **both**:
   - Frontend (Vite) on `http://localhost:5173`
   - Backend (Cloudflare Pages Functions) on `http://localhost:8788`

   The frontend automatically proxies `/api/*` requests to the Functions dev server.

### Available Scripts

| Script | Description |
|--------|-------------|
| `npm run dev` | Start frontend + backend (parallel) |
| `npm run dev:frontend` | Start only Vite dev server |
| `npm run dev:functions` | Start only Pages Functions dev server |
| `npm run build` | Build frontend for production |
| `npm run deploy` | Build and deploy to Cloudflare Pages |
| `npm run db:migrate:local` | Run D1 migrations locally |
| `npm run db:migrate:prod` | Run D1 migrations in production ([check pending migrations first](./docs/DEPLOYMENT.md#%EF%B8%8F-before-running-production-migrations)) |
| `npm run db:seed:local` | Seed local database with test data |
| `npm run migrate:local` | Migrate photos to R2 and data to D1 (local) |
| `npm run migrate:local:dry` | Dry-run local migration |
| `npm run migrate:prod` | Migrate photos to R2 and data to D1 (production) |
| `npm run migrate:prod:dry` | Dry-run production migration |
| `npm run lint` | Run ESLint |
| `npm test` | Run all tests (API + E2E) |
| `npm run test:api` | Run API integration tests via `scripts/test-server.sh` |
| `npm run test:api:watch` | Run API tests in watch mode |
| `npm run test:coverage` | Run API tests with coverage reporting |
| `npm run test:e2e` | Run E2E smoke tests |
| `npm run test:e2e:ui` | Run E2E tests with UI |

**For migration details, see [docs/MIGRATION_GUIDE.md](./docs/MIGRATION_GUIDE.md)**

## Testing

This project includes comprehensive testing:

- **API Integration Tests** — Vitest against local Wrangler Pages dev
- **E2E Smoke Tests** — Playwright for critical user flows

```bash
# Run all tests
npm test

# Run API tests only
npm run test:api

# Run API coverage
npm run test:coverage

# Run E2E tests only
npm run test:e2e

# Interactive test UI
npm run test:api:ui
npm run test:e2e:ui
```

See [docs/TESTING.md](./docs/TESTING.md) for detailed testing guide.

## Database Schema

### `destinations` Table

| Column | Type | Description |
|--------|------|-------------|
| `id` | TEXT | Primary key (e.g., "iceland") |
| `name_en` | TEXT | Destination name (English) |
| `name_cs` | TEXT | Destination name (Czech) |
| `description_en` | TEXT | Description (English) |
| `description_cs` | TEXT | Description (Czech) |
| `lat` | REAL | Latitude |
| `lng` | REAL | Longitude |
| `continent` | TEXT | Continent name |
| `visited_at_year` | INTEGER | Year visited |
| `created_at` | DATETIME | Created timestamp |
| `updated_at` | DATETIME | Updated timestamp |

### `photos` Table

| Column | Type | Description |
|--------|------|-------------|
| `id` | TEXT | Primary key |
| `destination_id` | TEXT | Foreign key to `destinations.id` |
| `full_url` | TEXT | Full-size image URL |
| `thumb_url` | TEXT | Thumbnail image URL |
| `blur_url` | TEXT | Blur placeholder URL (optional) |
| `caption_en` | TEXT | Caption (English, optional) |
| `caption_cs` | TEXT | Caption (Czech, optional) |
| `sort_order` | INTEGER | Display order |
| `is_visible` | INTEGER | Visibility flag (1 = visible, 0 = hidden) |
| `created_at` | DATETIME | Created timestamp |

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/api/health` | Health check |
| `GET` | `/api/destinations` | List all destinations (supports `?year=` and `?continent=` filters) |
| `GET` | `/api/destinations/:id` | Get destination with photos |
| `GET` | `/api/photos/:destinationId` | Get photos for a specific destination |

All endpoints support CORS and include proper error handling.

### Example Response: GET `/api/destinations`

```json
{
  "data": [
    {
      "id": "colombia",
      "name_en": "Colombia",
      "name_cs": "Kolumbie",
      "description_en": "Caribbean coastline, colonial Cartagena...",
      "lat": 8.73,
      "lng": -74.55,
      "continent": "South America",
      "visited_at_year": 2024
    }
  ]
}
```

### Example Response: GET `/api/destinations/colombia`

```json
{
  "data": {
    "id": "colombia",
    "name_en": "Colombia",
    "photos": [
      {
        "id": "colombia-DJI_0659",
        "full_url": "/travel-map/DJI_0659.webp",
        "thumb_url": "/travel-map/DJI_0659-thumb.webp",
        "blur_url": null,
        "sort_order": 0,
        "is_visible": 1
      }
    ]
  }
}
```

## Production Deployment

The site (frontend + API) is a single Cloudflare Pages project named `my-website`, running at https://drobnik.dev and https://my-website-28k.pages.dev.

Cloudflare's Git integration builds and deploys it: a push to `main` goes to production, and pull requests get preview URLs. The D1 binding (`DB` → `my-website-db`) and R2 binding (`PHOTOS` → `my-website-photos`) are configured in the Cloudflare dashboard.

D1 migrations are not applied by that deployment. Run `npm run db:migrate:prod` when a change adds one, but [check pending migrations first](./docs/DEPLOYMENT.md#%EF%B8%8F-before-running-production-migrations): a pending seed migration that contains `DELETE` statements would wipe existing data.

See the [Deployment Guide](./docs/DEPLOYMENT.md) for details and [Cloudflare Setup](./CLOUDFLARE_SETUP.md) for the bindings.

## Project Structure

```
.
├── functions/            # Cloudflare Pages Functions (API)
│   ├── api/
│   │   ├── health.ts           # GET /api/health
│   │   └── destinations/
│   │       ├── index.ts        # GET /api/destinations
│   │       └── [id].ts         # GET /api/destinations/:id
│   └── types.d.ts
├── migrations/           # D1 database migrations
├── public/               # Static assets
│   └── travel-map/       # Photo files
├── scripts/              # Build, test & migration scripts
├── src/                  # Frontend source code
│   ├── components/       # React components
│   ├── data/             # Static data (travels.ts)
│   └── main.tsx          # React entry point
├── wrangler.toml         # Wrangler config (not read by Pages)
├── vite.config.ts        # Vite config (with API proxy)
└── package.json          # Dependencies & scripts
```

## Migration from Workers to Pages Functions

See [MIGRATION.md](./MIGRATION.md) for details on the architecture change from separate Worker deployment to unified Cloudflare Pages with Functions.

## License

Private project.
