#!/usr/bin/env bash
# =============================================================================
# destroy.sh — Tear down all Terraform-managed resources for an environment
#
# Usage:
#   ./scripts/destroy.sh <environment>
#
# DANGER: This will PERMANENTLY DELETE all infrastructure in the target
# environment. Data (RDS, S3) may be UNRECOVERABLE depending on tfvars settings.
#
# Production destroy is intentionally blocked — you must manually edit this
# script to enable it (safety gate).
# =============================================================================

set -euo pipefail

# ---- colours ----------------------------------------------------------------
RED='\033[0;31m'; YELLOW='\033[1;33m'; GREEN='\033[0;32m'; CYAN='\033[0;36m'; NC='\033[0m'
log_info()    { echo -e "${CYAN}[INFO]${NC}  $*"; }
log_success() { echo -e "${GREEN}[OK]${NC}    $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
log_error()   { echo -e "${RED}[ERROR]${NC} $*" >&2; }

# ---- arguments --------------------------------------------------------------
if [[ $# -lt 1 ]]; then
  log_error "Usage: $0 <environment>"
  exit 1
fi

ENVIRONMENT="$1"
VALID_ENVS=("dev" "prod")
if [[ ! " ${VALID_ENVS[*]} " =~ " ${ENVIRONMENT} " ]]; then
  log_error "Unknown environment '${ENVIRONMENT}'. Valid: ${VALID_ENVS[*]}"
  exit 1
fi

# ---- hard block for production ----------------------------------------------
if [[ "${ENVIRONMENT}" == "prod" ]]; then
  log_error "=================================================================="
  log_error "  PRODUCTION DESTROY IS BLOCKED."
  log_error "  Destroying production infrastructure requires:"
  log_error "    1. Setting deletion_protection=false in RDS manually"
  log_error "    2. Removing the block in this script (line ~42)"
  log_error "    3. Getting approval from the infra team lead"
  log_error "=================================================================="
  exit 1
fi

# ---- paths ------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ENV_DIR="${REPO_ROOT}/environments/${ENVIRONMENT}"

if [[ ! -d "${ENV_DIR}" ]]; then
  log_error "Environment directory not found: ${ENV_DIR}"
  exit 1
fi

# ---- pre-flight -------------------------------------------------------------
command -v terraform >/dev/null 2>&1 || { log_error "terraform not found in PATH"; exit 1; }
command -v aws       >/dev/null 2>&1 || { log_error "aws CLI not found in PATH";  exit 1; }

log_info "Verifying AWS credentials..."
AWS_IDENTITY=$(aws sts get-caller-identity --output json) || {
  log_error "AWS credentials not configured."
  exit 1
}
AWS_ACCOUNT=$(echo "${AWS_IDENTITY}" | python3 -c "import sys,json; print(json.load(sys.stdin)['Account'])")
log_info "AWS Account: ${AWS_ACCOUNT}"

# ---- final confirmation -----------------------------------------------------
echo ""
log_warn "============================================================"
log_warn "  WARNING: You are about to DESTROY all infrastructure in:"
log_warn "  Environment: ${ENVIRONMENT}"
log_warn "  AWS Account: ${AWS_ACCOUNT}"
log_warn ""
log_warn "  THIS CANNOT BE UNDONE."
log_warn "============================================================"
echo ""
read -rp "  Type the environment name to confirm destruction: " CONFIRM_ENV

if [[ "${CONFIRM_ENV}" != "${ENVIRONMENT}" ]]; then
  log_info "Confirmation mismatch. Destroy aborted."
  exit 0
fi

read -rp "  Are you absolutely sure? Type 'destroy' to proceed: " CONFIRM_WORD
if [[ "${CONFIRM_WORD}" != "destroy" ]]; then
  log_info "Destroy aborted."
  exit 0
fi

# ---- init + destroy ---------------------------------------------------------
cd "${ENV_DIR}"
log_info "Running terraform init..."
terraform init -input=false -reconfigure

log_info "Planning destroy..."
terraform plan -destroy \
  -var-file="terraform.tfvars" \
  -out="tfplan-destroy.binary" \
  -input=false

echo ""
log_warn "Review the destroy plan above carefully before proceeding."
read -rp "  Apply the destroy plan? Type 'yes': " FINAL_CONFIRM
if [[ "${FINAL_CONFIRM}" != "yes" ]]; then
  rm -f tfplan-destroy.binary
  log_info "Destroy aborted at final confirmation."
  exit 0
fi

log_info "Destroying environment: ${ENVIRONMENT}..."
terraform apply -input=false tfplan-destroy.binary

rm -f tfplan-destroy.binary
log_success "Environment '${ENVIRONMENT}' has been destroyed."

// Updated: 2024-06-07

// Updated: 2024-08-28

// Updated: 2024-09-26

// Updated: 2024-11-29

// Updated: 2025-02-10

// Updated: 2025-03-31

// Updated: 2025-04-10

// Updated: 2025-04-11

// Updated: 2025-07-07

// Updated: 2025-08-08

// Updated: 2025-08-27

// Updated: 2026-01-05

// Updated: 2026-02-10
