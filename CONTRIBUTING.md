## Our Commitment

At Aivar, we prioritize code quality, security, and collaboration. Please review and follow these guidelines to ensure a smooth contribution process.

---

## Pre-Commit Hooks: Secret Scanning

**All code contributions must pass automated secret scanning before they can be committed or pushed.**

We use [pre-commit](https://pre-commit.com/) with [Gitleaks](https://github.com/gitleaks/gitleaks) to prevent accidental inclusion of secrets such as API keys, passwords, or sensitive tokens. We have common standard checks in place.

### Setup Instructions

1. **Install pre-commit** (requires Python):

   ```
   brew install pre-commit
   ```

2. **Install the pre-commit hook in your local repository:**

   ```
   pre-commit install
   ```

3. **(Recommended) Scan all files before your first commit:**

   ```
   pre-commit run --all-files
   ```

> On every commit and push, pre-commit hook will scan your changes for secrets and other defined rules. If any descrepancies are found, your commit or push will be blocked until the issue is fixed.

---

## Development Standards

### Python

- Follow [PEP 8](https://www.python.org/dev/peps/pep-0008/) style guidelines.
- Use type hints and docstrings for new functions and classes.
- Write unit tests for new features and bug fixes.
- Use virtual environments for dependency management.

### Terraform

- Follow [Terraform best practices](https://www.terraform.io/docs/language/index.html).
- Use descriptive names for resources and variables.
- Document all modules and variables.
- Validate and format code with:

  ```
  terraform fmt -recursive
  terraform validate
  ```

---

## Pull Request Process

1. Fork the repository and create a feature branch.
2. Make your changes, ensuring all pre-commit checks pass.
3. Write clear, concise commit messages.
4. Open a pull request and fill out the PR template.
5. Request reviews from the appropriate team or code owners.

---
