# Development environment values for academy-platform
replicaCount: ${replica_count}

namespace: academy-platform-dev

image:
  repository: ${image_repository}
  pullPolicy: Always
  tag: "${image_tag}"

ingress:
  enabled: ${ingress_enabled}
  className: "${ingress_class}"
  hosts:
    - host: academy-platform.dev.local
      paths:
        - path: /
          pathType: Prefix

autoscaling:
  enabled: false

env:
  NODE_ENV: development
  DATABASE_URL: "postgresql://postgres:postgres@postgres:5432/academy-platform"
  EVENTSTORE_CONNECTION_STRING: "esdb://eventstore:2113?tls=false"

postgres:
  enabled: true

eventstore:
  enabled: true
  image:
    repository: 055370383517.dkr.ecr.eu-central-1.amazonaws.com/be-academy-eventstore
    tag: ${image_tag}

resources:
  limits:
    cpu: ${cpu_limit}
    memory: ${memory_limit}
  requests:
    cpu: ${cpu_request}
    memory: ${memory_request}
    memory: ${memory_request}

autoscaling:
  enabled: false

env:
  - name: APP_NAME
    value: "MagicAI Development"
  - name: APP_ENV
    value: "${environment}"
  - name: APP_USER
    value: "root"
  - name: APP_GROUP
    value: "root"
  - name: APP_KEY
    value: "base64:p+QW2LZaAG6vbrkrn6GYHrZW0z7mj+rVbf9KRBLThsM="
  - name: DB_CONNECTION
    value: "mysql"
  - name: DB_HOST
    value: "${db_host}"
  - name: DB_PORT
    value: "${db_port}"
  - name: DB_DATABASE
    value: "${db_name}"
  - name: DB_USERNAME
    value: "${db_username}"
  - name: DB_PASSWORD
    value: "${db_password}"
  - name: DISABLE_AUTORUN_FIX_OWNER_GROUP
    value: "1"
  - name: PHP_MAX_EXECUTION_TIME
    value: "6000"

# Liveness and readiness probes for development
livenessProbe:
  httpGet:
    path: /login
    port: http
  initialDelaySeconds: 60
  periodSeconds: 30
  timeoutSeconds: 30
  failureThreshold: 5

readinessProbe:
  httpGet:
    path: /login
    port: http
  initialDelaySeconds: 30
  periodSeconds: 10
  timeoutSeconds: 10
  failureThreshold: 3

# Development database configuration
database:
  host: "${db_host}"
  port: "${db_port}"
  name: "${db_name}"
  username: "${db_username}"
  password: "${db_password}"

# Development Redis configuration
redis:
  host: "${redis_host}"
  port: "${redis_port}"
  password: "${redis_password}"

# Development storage
storage:
  driver: "local"