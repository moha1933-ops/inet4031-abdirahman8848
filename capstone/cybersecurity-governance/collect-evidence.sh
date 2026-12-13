#!/bin/bash

set -u

BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
OUT="$BASE_DIR/evidence/run-$TIMESTAMP"

mkdir -p "$OUT"

echo "Cybersecurity & Governance Evidence Collection"
echo "Timestamp: $TIMESTAMP"
echo "Evidence directory: $OUT"
echo

echo "[1/6] Environment and Kubernetes status..."
{
    echo "=== DATE ==="
    date
    echo
    echo "=== NODE ==="
    kubectl get nodes -o wide
    echo
    echo "=== PODS ==="
    kubectl get pods -A
    echo
    echo "=== NETWORK POLICIES ==="
    kubectl get networkpolicy -A
    echo
    echo "=== DEPLOYMENTS ==="
    kubectl get deployments -A
} > "$OUT/environment.txt" 2>&1

echo "[2/6] Repository secret scan..."
gitleaks detect \
    --source "$BASE_DIR/../.." \
    --report-format json \
    --report-path "$OUT/gitleaks.json" \
    > "$OUT/gitleaks-output.txt" 2>&1 || true

echo "[3/6] OpenTofu Checkov scan..."
if [ -x "$HOME/cybersecurity-governance-venv/bin/checkov" ]; then
    "$HOME/cybersecurity-governance-venv/bin/checkov" \
        -d "$BASE_DIR/../../week-5" \
        --framework terraform \
        -o json \
        > "$OUT/checkov.json" 2>&1 || true
else
    echo "Checkov virtual environment not found." > "$OUT/checkov.json"
fi

echo "[4/6] Trivy configuration scan..."
trivy config \
    --format json \
    --output "$OUT/trivy-config.json" \
    "$BASE_DIR/../../week-5" \
    > "$OUT/trivy-config-output.txt" 2>&1 || true

echo "[5/6] Kubernetes workload scan..."
kubectl get deploy web db -o yaml 2>/dev/null | \
    kube-score score - \
    > "$OUT/kube-score.txt" 2>&1 || true

echo "[6/6] Tool versions..."
{
    echo "Trivy:"
    trivy --version
    echo
    echo "Gitleaks:"
    gitleaks version
    echo
    echo "kube-score:"
    kube-score version
    echo
    echo "Checkov:"
    if [ -x "$HOME/cybersecurity-governance-venv/bin/checkov" ]; then
        "$HOME/cybersecurity-governance-venv/bin/checkov" --version
    fi
} > "$OUT/tool-versions.txt" 2>&1

echo
echo "========================================"
echo "EVIDENCE COLLECTION COMPLETE"
echo "========================================"
echo "Saved to:"
echo "$OUT"
echo
echo "Files collected:"
ls -lh "$OUT"
