#!/usr/bin/env bash
# =============================================================================
# deploy.sh — Apply a Terraform plan to a target environment
#
# Usage:
#   ./scripts/deploy.sh <environment> [--auto-approve]
#
# Examples:
#   ./scripts/deploy.sh dev --auto-approve   # CI mode, no interactive prompt
#   ./scripts/deploy.sh prod                 # interactive approval required
#
# Workflow:
#   1. Verifies AWS credentials and account guard-rails
#   2. Runs terraform init (idempotent)
#   3. Runs terraform plan and saves binary plan file
#   4. Applies the saved plan (interactive unless --auto-approve is set)
#   5. Prints key outputs on success
# =============================================================================

set -euo pipefail

# ---- colours ----------------------------------------------------------------
if [ -t 1 ]; then
  RED='\033[0;31m'; YELLOW='\033[1;33m'; GREEN='\033[0;32m'; CYAN='\033[0;36m'; NC='\033[0m'
else
  RED=''; YELLOW=''; GREEN=''; CYAN=''; NC=''
fi

log_info()    { echo -e "${CYAN}[INFO]${NC}  $*"; }
log_success() { echo -e "${GREEN}[OK]${NC}    $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
log_error()   { echo -e "${RED}[ERROR]${NC} $*" >&2; }

# ---- arguments --------------------------------------------------------------
if [[ $# -lt 1 ]]; then
  log_error "Usage: $0 <environment> [--auto-approve]"
  exit 1
fi

ENVIRONMENT="$1"
AUTO_APPROVE=false
for arg in "${@:2}"; do
  [[ "$arg" == "--auto-approve" ]] && AUTO_APPROVE=true
done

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
DEPLOY_LOG="${REPO_ROOT}/deploy-${ENVIRONMENT}-$(date +%Y%m%d-%H%M%S).log"

# ---- pre-flight -------------------------------------------------------------
log_info "Checking required tools..."
command -v terraform >/dev/null 2>&1 || { log_error "terraform not found in PATH"; exit 1; }
command -v aws       >/dev/null 2>&1 || { log_error "aws CLI not found in PATH";  exit 1; }

log_info "Verifying AWS credentials..."
AWS_IDENTITY=$(aws sts get-caller-identity --output json) || {
  log_error "AWS credentials not configured."
  exit 1
}
AWS_ACCOUNT=$(echo "${AWS_IDENTITY}" | python3 -c "import sys,json; print(json.load(sys.stdin)['Account'])")
AWS_ARN=$(echo "${AWS_IDENTITY}"     | python3 -c "import sys,json; print(json.load(sys.stdin)['Arn'])")
log_info "AWS Account : ${AWS_ACCOUNT}"
log_info "Caller ARN  : ${AWS_ARN}"

# ---- production safeguard ---------------------------------------------------
if [[ "${ENVIRONMENT}" == "prod" && "${AUTO_APPROVE}" == "true" ]]; then
  log_warn "=========================================================="
  log_warn "  PRODUCTION + --auto-approve detected."
  log_warn "  Auto-approve is disabled for prod to prevent accidents."
  log_warn "=========================================================="
  AUTO_APPROVE=false
fi

if [[ "${ENVIRONMENT}" == "prod" ]]; then
  echo ""
  log_warn "You are about to apply changes to PRODUCTION."
  read -rp "  Type 'yes' to confirm: " CONFIRM
  if [[ "${CONFIRM}" != "yes" ]]; then
    log_info "Deployment aborted."
    exit 0
  fi
fi

# ---- init -------------------------------------------------------------------
cd "${ENV_DIR}"
log_info "Running terraform init..."
terraform init -input=false -reconfigure

# ---- plan -------------------------------------------------------------------
log_info "Generating plan..."
terraform plan \
  -var-file="terraform.tfvars" \
  -out="${PLAN_FILE}" \
  -input=false

# ---- apply ------------------------------------------------------------------
log_info "Applying plan to environment: ${ENVIRONMENT}"
APPLY_ARGS=("-input=false")
[[ "${AUTO_APPROVE}" == "true" ]] && APPLY_ARGS+=("-auto-approve")

terraform apply "${APPLY_ARGS[@]}" "${PLAN_FILE}" 2>&1 | tee "${DEPLOY_LOG}"

# ---- post-apply: print outputs ----------------------------------------------
log_success "Deployment complete!"
log_info "Key outputs:"
terraform output -json | python3 -c "
import sys, json
outputs = json.load(sys.stdin)
for key, val in sorted(outputs.items()):
    if not val.get('sensitive', False):
        print(f'  {key} = {val[\"value\"]}')
    else:
        print(f'  {key} = <sensitive>')
"

# Clean up binary plan file (contains potential secrets in encoded form)
rm -f "${PLAN_FILE}"
log_info "Deploy log saved to: ${DEPLOY_LOG}"

// Updated: 2024-06-19

// Updated: 2024-07-08

// Updated: 2024-08-14

// Updated: 2024-09-12

// Updated: 2024-10-31

// Updated: 2024-11-05

// Updated: 2025-04-02

// Updated: 2025-05-16

// Updated: 2025-06-04

// Updated: 2025-06-10

// Updated: 2025-07-07

// Updated: 2025-08-01

// Updated: 2025-09-09

// Updated: 2025-09-25

// Updated: 2025-10-01

// Updated: 2025-11-21

// Updated: 2025-11-28

// Updated: 2026-03-02
