# Development environment values for magic-ai
replicaCount: ${replica_count}

image:
  repository: ${image_repository}
  pullPolicy: Always
  tag: "${image_tag}"

service:
  type: ClusterIP
  port: 80

ingress:
  enabled: ${ingress_enabled}
  className: "${ingress_class}"
  annotations:
    # ALB configuration with HTTPS support
    alb.ingress.kubernetes.io/scheme: internet-facing
    alb.ingress.kubernetes.io/target-type: ip
    alb.ingress.kubernetes.io/healthcheck-path: "/"
    alb.ingress.kubernetes.io/healthcheck-port: "80"
    alb.ingress.kubernetes.io/healthcheck-protocol: "HTTP"
    alb.ingress.kubernetes.io/healthcheck-interval-seconds: "30"
    alb.ingress.kubernetes.io/healthcheck-timeout-seconds: "5"
    alb.ingress.kubernetes.io/healthy-threshold-count: "5"
    alb.ingress.kubernetes.io/unhealthy-threshold-count: "2"
    alb.ingress.kubernetes.io/listen-ports: '[{"HTTP": 80}, {"HTTPS": 443}]'
    alb.ingress.kubernetes.io/ssl-redirect: "443"
    # SSL Certificate
    alb.ingress.kubernetes.io/certificate-arn: "arn:aws:acm:eu-central-1:055370383517:certificate/62254cff-ee83-4115-bec8-da4a5f52eaad"
    # SSL Policy
    alb.ingress.kubernetes.io/ssl-policy: "ELBSecurityPolicy-TLS13-1-2-Res-2021-06"
    # Deletion protection
    alb.ingress.kubernetes.io/load-balancer-attributes: "deletion_protection.enabled=false"
  hosts:
    - host: ${ingress_host}
      paths:
        - path: /
          pathType: Prefix
  tls:
    - secretName: magic-ai-dev-tls
      hosts:
        - ${ingress_host}

resources:
  limits:
    cpu: ${cpu_limit}
    memory: ${memory_limit}
  requests:
    cpu: ${cpu_request}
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