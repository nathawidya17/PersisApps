This is a [Next.js](https://nextjs.org) project bootstrapped with [`create-next-app`](https://nextjs.org/docs/app/api-reference/cli/create-next-app).

## Getting Started

First, run the development server:

```bash
npm run dev
# or
yarn dev
# or
pnpm dev
# or
bun dev
```

Open [http://localhost:3000](http://localhost:3000) with your browser to see the result.

You can start editing the page by modifying `app/page.tsx`. The page auto-updates as you edit the file.

This project uses [`next/font`](https://nextjs.org/docs/app/building-your-application/optimizing/fonts) to automatically optimize and load [Geist](https://vercel.com/font), a new font family for Vercel.

## Production container

Set the public Supabase values in your build environment, then build the image:

```bash
docker build --platform linux/amd64 -t persis-app:local \
  --build-arg NEXT_PUBLIC_SUPABASE_URL \
  --build-arg NEXT_PUBLIC_SUPABASE_ANON_KEY .
```

Use the Supabase project URL and **anon (public) key**, never the service-role key. The build loads the Supabase route modules, so both public values are required. You can also pass `NEXT_PUBLIC_BANK_NAME`, `NEXT_PUBLIC_ACCOUNT_NUMBER`, `NEXT_PUBLIC_ACCOUNT_HOLDER`, and `NEXT_PUBLIC_REGISTRATION_FEE` as build arguments to override the existing payment defaults. Verify the displayed payment information before deploying. Next.js inlines these public values; changing them requires a rebuild.

Keep runtime credentials in a file outside the build context, readable only by the deploy user. Start the container behind an HTTPS reverse proxy (the production login cookie is secure):

```bash
docker run --rm --env-file /path/to/persis.runtime.env \
  -p 127.0.0.1:3000:3000 persis-app:local
```

- `DATABASE_URL`: MySQL connection URL for an existing database matching the Prisma schema. The container does not migrate or seed it.
- `JWT_SECRET`: Set a strong random secret to override the application's built-in fallback.
- `SUPABASE_SERVICE_ROLE_KEY`: Runtime-only; set if upload routes need service-role access. Otherwise they use the baked anon key, whose Storage policies must permit the required operations on `ppdb_uploads`.

## Learn More

To learn more about Next.js, take a look at the following resources:

- [Next.js Documentation](https://nextjs.org/docs) - learn about Next.js features and API.
- [Learn Next.js](https://nextjs.org/learn) - an interactive Next.js tutorial.

You can check out [the Next.js GitHub repository](https://github.com/vercel/next.js) - your feedback and contributions are welcome!

## Deploy on Vercel

The easiest way to deploy your Next.js app is to use the [Vercel Platform](https://vercel.com/new?utm_medium=default-template&filter=next.js&utm_source=create-next-app&utm_campaign=create-next-app-readme) from the creators of Next.js.

Check out our [Next.js deployment documentation](https://nextjs.org/docs/app/building-your-application/deploying) for more details.
# PersisSppApps
