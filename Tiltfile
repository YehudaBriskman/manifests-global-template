# Tiltfile - Main Development Environment Configuration
# Load project configuration
load('ext://dotenv', 'dotenv')

# Load environment variables
dotenv('.env.tilt')

# Load project config
config_file = read_file('manifests/config/project.config')
config = {}
for line in config_file.split('\n'):
    line = line.strip()
    if line and not line.startswith('#'):
        if '=' in line:
            key, value = line.split('=', 1)
            config[key.strip()] = value.strip()

# Project settings
PROJECT_NAME = config.get('PROJECT_NAME', 'my-project')
SERVICES = config.get('SERVICES', 'api').replace('"', '').split()

# Analytics
analytics_settings(config.get('TILT_ANALYTICS', 'false') == 'true')

# Docker Compose - Database
docker_compose('manifests/docker/docker-compose.db.yml')

# Docker Compose - Full stack (optional, uncomment if needed)
# docker_compose('manifests/docker/docker-compose.yml')

# Load service configurations
for service in SERVICES:
    # Check if service has a Tiltfile
    service_tiltfile = 'services/{}/Tiltfile'.format(service)
    if os.path.exists(service_tiltfile):
        include(service_tiltfile)
    else:
        # Default service configuration
        docker_build(
            '{}/{}'.format(config.get('DOCKER_REGISTRY', 'mycompany'), service),
            'services/{}'.format(service),
            dockerfile='services/{}/Dockerfile'.format(service),
            live_update=[
                sync('services/{}/src'.format(service), '/app/src'),
                run('cd /app && npm install', trigger=['services/{}/package.json'.format(service)])
            ] if config.get('HOT_RELOAD', 'true') == 'true' else []
        )

# Port forwards
k8s_resource(
    'api',
    port_forwards=[
        '{}:8080'.format(config.get('API_PORT', '8080'))
    ]
)

# Custom buttons for common tasks
local_resource(
    'db-migrate',
    cmd='./manifests/scripts/db/migrate.sh',
    resource_deps=[],
    trigger_mode=TRIGGER_MODE_MANUAL,
    auto_init=False,
    labels=['database']
)

local_resource(
    'db-seed',
    cmd='./manifests/scripts/db/seed.sh',
    resource_deps=[],
    trigger_mode=TRIGGER_MODE_MANUAL,
    auto_init=False,
    labels=['database']
)

local_resource(
    'db-reset',
    cmd='./manifests/scripts/db/reset.sh',
    resource_deps=[],
    trigger_mode=TRIGGER_MODE_MANUAL,
    auto_init=False,
    labels=['database']
)

local_resource(
    'git-sync-all',
    cmd='./manifests/scripts/git/sync-all.sh',
    resource_deps=[],
    trigger_mode=TRIGGER_MODE_MANUAL,
    auto_init=False,
    labels=['git']
)

# Load custom Tilt extensions
load_dynamic('manifests/tilt/extensions.tilt')

print('''
┌──────────────────────────────────────────┐
│  🚀 {} Development Environment  │
└──────────────────────────────────────────┘
Services: {}
Database: Running on port {}
'''.format(PROJECT_NAME, ', '.join(SERVICES), config.get('DB_PORT', '5432')))
