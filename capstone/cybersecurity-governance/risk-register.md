# Cybersecurity and Governance Risk Register

## Risk Assessment

| ID | Risk | Evidence | Impact | Likelihood | Risk Before Remediation | Mitigation Strategy | Risk After Remediation |
|---|---|---|---|---|---|---|---|
| RISK-01 | Container image contains HIGH vulnerabilities | trivy-image-before.json | High | High | High | Review Trivy findings and update vulnerable packages or rebuild the image using secure dependencies | Medium |
| RISK-02 | Kubernetes workloads do not meet all recommended security configurations | kube-score.txt | High | Medium | High | Review kube-score findings and harden workload security configuration | Medium |
| RISK-03 | Containers do not define ephemeral storage requests and limits | kube-score.txt | Medium | Medium | Medium | Configure appropriate ephemeral storage requests and limits | Low |
| RISK-04 | Container root filesystem is writable | kube-score.txt | Medium | Medium | Medium | Configure readOnlyRootFilesystem where application functionality allows | Low |
| RISK-05 | Infrastructure configuration contains failed security checks | checkov-before.json | High | Medium | High | Review failed Checkov controls and remediate applicable OpenTofu configuration findings | Medium |
| RISK-06 | Secrets could be committed to repository history | gitleaks-report.json | High | Low | Medium | Continue full-history secret scanning and prevent unresolved secrets from being merged | Low |
| RISK-07 | Unauthorized changes could reach the default branch | environment-checkpoint.txt | High | Low | Medium | Maintain protect-master ruleset and require pull request checks before merge | Low |
| RISK-08 | Database traffic could be exposed if network controls are removed or misconfigured | environment-checkpoint.txt | High | Low | Medium | Maintain and verify the db-clients NetworkPolicy and include it in evidence collection | Low |

## Risk Review

The initial security scans identified vulnerabilities and configuration weaknesses that require continued review during the capstone. Trivy identified HIGH vulnerabilities in the application image, while Checkov and kube-score identified infrastructure and Kubernetes configuration findings. Gitleaks did not identify unresolved secrets in the repository history.

The mitigation strategies above will be used during remediation work. Before-and-after evidence will demonstrate whether each mitigation reduces the associated risk. Risks that cannot reasonably be remediated will be documented and reviewed as accepted risks rather than being hidden or ignored.
