# IA 462 Lab 4 - Supply-Chain Security

## Project Overview

This repository contains a simple Flask application designed to demonstrate software supply-chain security, dependency management, and secure version control. The application is packaged in a hardened Docker container and uses a GitHub Actions CI/CD pipeline to identify vulnerabilities and prevent insecure dependencies from being merged into the main branch.

## Supply-Chain Security Controls

### Pinning vs. Floating Dependencies

Flask and Werkzeug are pinned to exact versions in requirements.txt. A requirements.lock file was generated using pip-tools to pin dependencies and provide SHA-256 hashes. The Docker base image is also pinned to a specific SHA-256 digest. These controls improve build reproducibility and reduce the risk of unexpected or tampered dependency updates.

### GitHub Dependency Security Tools

The GitHub dependency graph, Dependabot alerts, Dependabot security updates, secret scanning, and push protection were enabled. Dependabot was configured to check Python packages, Docker images, and GitHub Actions for updates weekly.

### Dependency Confusion & Supply Chain Attacks

Exact dependency versions and hash verification help reduce the risk of installing unexpected or tampered packages. Branch protection also prevents unreviewed or insecure changes from being directly merged into the main branch.

### Securing Dependencies in GitHub Actions

GitHub Actions are pinned to full commit SHAs instead of relying on floating version tags. Workflow permissions are restricted to those needed by each workflow. Branch protection requires pull requests, passing security checks, conversation resolution, and one approving review.

### Software Bill of Materials (SBOM)

Syft is used to generate an inventory of the software packages contained within the Docker image. Local SBOM snapshots are stored in the sboms directory in SPDX JSON, CycloneDX JSON, and human-readable table formats. GitHub's dependency graph was also used to export an SPDX SBOM.

### Integrating Dependency Scanning into CI/CD

The security pipeline contains four jobs:

- Build Docker Image
- Vulnerability Scan (Trivy)
- Generate SBOM (Syft, SPDX)
- Python Dependency Audit (pip-audit)

Trivy scans the Docker image for HIGH and CRITICAL vulnerabilities with available fixes, while pip-audit checks Python dependencies for known vulnerabilities. Failed security checks prevent pull requests from being merged.

### GitHub's Dependency Review Action

The Dependency Review workflow examines dependency changes introduced through pull requests. It fails when dependencies contain HIGH or CRITICAL vulnerabilities or prohibited licenses, including GPL-2.0 and AGPL-3.0.

## Additional Vulnerability Remediation

The original dependency versions provided in the lab instructions contained known vulnerabilities at the time of testing. Flask was updated from 3.0.3 to 3.1.3, and Werkzeug was updated from 3.0.3 to 3.1.9.

The Trivy action was updated from v0.28.0 to v0.36.0 because the original action referenced an unavailable setup action.

The Dockerfile was also modified to install a patched version of libzstd1 and remove unnecessary setuptools packages containing vulnerable vendored dependencies.

After these changes, all four security pipeline jobs passed on the main branch without lowering the vulnerability scanning requirements.

## How to Reproduce the Vulnerable PR Demo

1. Create a new branch named test/introduce-vulnerable-dep from main.
2. Change Flask and Werkzeug to version 2.0.0 in requirements.txt.
3. Regenerate requirements.lock with SHA-256 hashes using pip-compile.
4. Commit and push the changes to the test branch.
5. Open a pull request targeting main.
6. Observe the failed Dependency Review, pip-audit, and Trivy checks.
7. Close the pull request without merging it.

During testing, Dependency Review identified two vulnerable packages, and pip-audit reported 24 vulnerability findings across two packages. The vulnerable pull request was closed without merging, preserving the hardened main branch.

## Solo Lab Completion

Because this lab was completed individually, the required reviewer approval setting was temporarily disabled to allow the legitimate SBOM and README pull requests to be merged. All five required automated security checks and the remaining branch protection settings were kept enabled. The one-approval requirement is to be restored following completion of the README pull request.

## Conclusion

This lab demonstrates how dependency pinning, vulnerability scanning, automated security checks, branch protection, and SBOM generation can work together to improve software supply-chain security. The vulnerable pull request demonstrated that these controls can detect and block insecure dependencies before they are introduced into the main branch.