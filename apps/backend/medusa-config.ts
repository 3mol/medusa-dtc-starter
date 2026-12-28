import { loadEnv, defineConfig } from '@medusajs/framework/utils'

loadEnv(process.env.NODE_ENV || 'development', process.cwd())

const isDev = process.env.NODE_ENV === 'development'
const disableDbSsl =
  process.env.DATABASE_SSL === 'false' ||
  (process.env.DATABASE_SSL === undefined && isDev)
const disableCookieSecure = process.env.COOKIE_SECURE === 'false'
const hmrEnabled = process.env.MEDUSA_ADMIN_HMR !== 'false'

const parseAllowedHosts = (): true | string[] => {
  const raw = process.env.ADMIN_ALLOWED_HOSTS?.trim()
  if (!raw || raw === 'true' || raw === '*') {
    return true
  }
  return raw
    .split(',')
    .map((h) => h.trim())
    .filter(Boolean)
}

module.exports = defineConfig({
  projectConfig: {
    databaseUrl: process.env.DATABASE_URL,
    redisUrl: process.env.REDIS_URL,
    databaseDriverOptions: disableDbSsl
      ? {
          ssl: false,
          sslmode: 'disable',
        }
      : undefined,
    cookieOptions: disableCookieSecure
      ? {
          secure: false,
          sameSite: 'lax' as const,
        }
      : undefined,
    http: {
      storeCors: process.env.STORE_CORS!,
      adminCors: process.env.ADMIN_CORS!,
      authCors: process.env.AUTH_CORS!,
      jwtSecret: process.env.JWT_SECRET || 'supersecret',
      cookieSecret: process.env.COOKIE_SECRET || 'supersecret',
    },
  },
  admin: {
    vite: () => {
      return {
        server: {
          host: '0.0.0.0',
          allowedHosts: parseAllowedHosts(),
          hmr: hmrEnabled
            ? {
                port: 5173,
                clientPort: Number(process.env.MEDUSA_ADMIN_HMR_CLIENT_PORT || 5173),
              }
            : false,
        },
      }
    },
  },
})
