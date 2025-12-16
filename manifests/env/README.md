# Environment Variables

This directory contains environment variable templates for different services and contexts.

## Files

- `.env.tilt.example` - Tilt development environment
- `.env.api.example` - API service configuration
- `.env.frontend.example` - Frontend service configuration
- `.env.worker.example` - Worker service configuration

## Setup

1. Copy the Tilt environment file:
```bash
cp manifests/env/.env.tilt.example .env.tilt
```

2. Copy service-specific environment files:
```bash
cp manifests/env/.env.api.example services/api/.env
cp manifests/env/.env.frontend.example services/frontend/.env
cp manifests/env/.env.worker.example services/worker/.env
```

3. Update values with your actual configuration

## Configuration Hierarchy

1. **Project Config** (`manifests/config/project.config`)
   - Shared configuration across all services
   - Used by scripts and Docker Compose

2. **Tilt Environment** (`.env.tilt`)
   - Development environment settings
   - Used by Tilt for orchestration

3. **Service Environments** (`services/*/env`)
   - Service-specific configuration
   - Used by individual applications

## Important Variables

### Database

```bash
DATABASE_URL=postgresql://user:password@host:port/database
DB_HOST=localhost
DB_PORT=5432
DB_NAME=myproject_db
DB_USER=postgres
DB_PASSWORD=postgres
```

### API Keys

⚠️ **Never commit actual API keys to version control**

```bash
# Add to your local .env files only
JWT_SECRET=your-secret-key-here
STRIPE_SECRET_KEY=sk_test_...
SENDGRID_API_KEY=SG...
AWS_ACCESS_KEY_ID=AKIA...
AWS_SECRET_ACCESS_KEY=...
```

### Feature Flags

```bash
ENABLE_SWAGGER=true
ENABLE_GRAPHQL=false
ENABLE_ANALYTICS=false
DEBUG_MODE=true
```

## Environment-Specific Configuration

### Development
```bash
NODE_ENV=development
DEBUG_MODE=true
LOG_LEVEL=debug
HOT_RELOAD=true
```

### Staging
```bash
NODE_ENV=staging
DEBUG_MODE=false
LOG_LEVEL=info
```

### Production
```bash
NODE_ENV=production
DEBUG_MODE=false
LOG_LEVEL=warn
```

## Security Best Practices

1. **Never commit .env files** - They're in .gitignore
2. **Use strong secrets** in production
3. **Rotate API keys** regularly
4. **Use environment-specific values**
5. **Store production secrets** in a secrets manager (AWS Secrets Manager, HashiCorp Vault, etc.)

## Loading Environment Variables

### Node.js
```javascript
// Using dotenv
require('dotenv').config();

// Access variables
const dbHost = process.env.DB_HOST;
```

### Python
```python
# Using python-dotenv
from dotenv import load_dotenv
import os

load_dotenv()
db_host = os.getenv('DB_HOST')
```

### Go
```go
// Using godotenv
import "github.com/joho/godotenv"

godotenv.Load()
dbHost := os.Getenv("DB_HOST")
```

## Validation

Add environment variable validation at application startup:

```javascript
// Example validation
const requiredVars = [
  'DATABASE_URL',
  'JWT_SECRET',
  'REDIS_URL'
];

for (const varName of requiredVars) {
  if (!process.env[varName]) {
    throw new Error(`Missing required environment variable: ${varName}`);
  }
}
```

## Troubleshooting

### Variables Not Loading

1. Check file is named `.env` (not `.env.example`)
2. Verify file is in correct location
3. Ensure no spaces around `=` in assignments
4. Restart your application after changes

### Wrong Values

1. Check for duplicate variable definitions
2. Verify load order (files loaded later override earlier ones)
3. Check for shell variable expansion issues

### Docker Issues

Use environment file with docker-compose:
```bash
docker-compose --env-file .env.tilt up
```

Or specify in docker-compose.yml:
```yaml
services:
  api:
    env_file:
      - .env
```
