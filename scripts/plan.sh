#!/usr/bin/env bash
# =============================================================================
# plan.sh — Run `terraform plan` for a target environment
#
# Usage:
#   ./scripts/plan.sh <environment> [extra terraform flags]
#
# Examples:
#   ./scripts/plan.sh dev
#   ./scripts/plan.sh prod -var="app_image=123456789012.dkr.ecr.us-east-1.amazonaws.com/myapp:v1.2.3"
#
# Requirements:
#   - terraform >= 1.5.0
#   - AWS credentials in environment (IAM role, AWS_PROFILE, or instance profile)
#   - AWS CLI for ECR login if you need to pull private images
# =============================================================================

set -euo pipefail

# ---- colours (disabled if not a terminal) -----------------------------------
if [ -t 1 ]; then
  RED='\033[0;31m'; YELLOW='\033[1;33m'; GREEN='\033[0;32m'; CYAN='\033[0;36m'; NC='\033[0m'
else
  RED=''; YELLOW=''; GREEN=''; CYAN=''; NC=''
fi

log_info()    { echo -e "${CYAN}[INFO]${NC}  $*"; }
log_success() { echo -e "${GREEN}[OK]${NC}    $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
log_error()   { echo -e "${RED}[ERROR]${NC} $*" >&2; }

# ---- argument handling ------------------------------------------------------
if [[ $# -lt 1 ]]; then
  log_error "Usage: $0 <environment> [extra terraform flags]"
  log_error "  environment: dev | prod"
  exit 1
fi

ENVIRONMENT="$1"
shift
EXTRA_ARGS=("$@")

VALID_ENVS=("dev" "prod")
if [[ ! " ${VALID_ENVS[*]} " =~ " ${ENVIRONMENT} " ]]; then
  log_error "Unknown environment '${ENVIRONMENT}'. Valid: ${VALID_ENVS[*]}"
  exit 1
fi

# ---- paths ------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ENV_DIR="${REPO_ROOT}/environments/${ENVIRONMENT}"
PLAN_FILE="${ENV_DIR}/tfplan-${ENVIRONMENT}.binary"

if [[ ! -d "${ENV_DIR}" ]]; then
  log_error "Environment directory not found: ${ENV_DIR}"
  exit 1
fi

# ---- pre-flight checks ------------------------------------------------------
log_info "Checking required tools..."
command -v terraform >/dev/null 2>&1 || { log_error "terraform not found in PATH"; exit 1; }
command -v aws       >/dev/null 2>&1 || { log_error "aws CLI not found in PATH";  exit 1; }

TF_VERSION=$(terraform version -json | python3 -c "import sys,json; print(json.load(sys.stdin)['terraform_version'])" 2>/dev/null || terraform version | head -1)
log_info "Terraform version: ${TF_VERSION}"

log_info "Verifying AWS credentials..."
AWS_IDENTITY=$(aws sts get-caller-identity --output json 2>/dev/null) || {
  log_error "AWS credentials not configured. Set AWS_PROFILE, AWS_ACCESS_KEY_ID, or use an IAM role."
  exit 1
}
AWS_ACCOUNT=$(echo "${AWS_IDENTITY}" | python3 -c "import sys,json; print(json.load(sys.stdin)['Account'])")
AWS_ARN=$(echo "${AWS_IDENTITY}"     | python3 -c "import sys,json; print(json.load(sys.stdin)['Arn'])")
log_info "AWS Account: ${AWS_ACCOUNT}"
log_info "Caller ARN : ${AWS_ARN}"

# Production safeguard: warn if not using the prod account
if [[ "${ENVIRONMENT}" == "prod" ]]; then
  log_warn "==================================================================="
  log_warn "  You are planning against PRODUCTION. Review the plan carefully."
  log_warn "==================================================================="
fi

# ---- terraform init ---------------------------------------------------------
cd "${ENV_DIR}"
log_info "Running terraform init in ${ENV_DIR}..."
terraform init -input=false -reconfigure

# ---- terraform validate -----------------------------------------------------
log_info "Validating configuration..."
terraform validate
log_success "Configuration is valid."

# ---- terraform plan ---------------------------------------------------------
log_info "Generating plan for environment: ${ENVIRONMENT}"
log_info "Plan output: ${PLAN_FILE}"

terraform plan \
  -var-file="terraform.tfvars" \
  -out="${PLAN_FILE}" \
  -input=false \
  "${EXTRA_ARGS[@]}"

log_success "Plan complete. Binary saved to: ${PLAN_FILE}"
log_info  "To apply this exact plan run:  ./scripts/deploy.sh ${ENVIRONMENT}"

// Updated: 2024-06-13

// Updated: 2024-06-27

// Updated: 2025-11-11

// Updated: 2026-01-05

// Updated: 2026-01-19
