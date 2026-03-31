# Contributing

Thanks for your interest in improving this lab!

## Getting Started

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/my-improvement`
3. Make your changes
4. Test with `terraform plan -var-file=terraform.tfvars` (no actual AWS resources needed for plan)
5. Commit: `git commit -m "feat: description of change"`
6. Push: `git push origin feature/my-improvement`
7. Open a Pull Request

## Guidelines

- **No hardcoded credentials** — AWS account IDs, passwords, tokens must never appear in code
- **No hardcoded paths** — use relative paths or `terraform output` references
- **Cost-conscious** — default settings should minimize AWS cost for learners
- **Document everything** — every variable needs a `description`, every module needs comments
- **Test destroy** — always verify `bash destroy.sh` works cleanly after your changes

## Code Style

- Terraform: follow [HashiCorp style conventions](https://developer.hashicorp.com/terraform/language/syntax/style)
- Shell scripts: use `set -euo pipefail`, quote variables, add `#!/bin/bash` shebang
- YAML: 2-space indent
- Markdown: one sentence per line for clean diffs

## Reporting Issues

Open an issue with:
- What you expected to happen
- What actually happened
- Output of `terraform version` and `aws sts get-caller-identity`

