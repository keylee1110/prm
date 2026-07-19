# CI/CD

## Pipelines

- `CI`: runs formatting checks, static analysis, tests, and a web release build on pull requests and pushes.
- `Deploy`: runs only from `main`, deploys the web build to GitHub Pages, and publishes a release APK as a 14-day workflow artifact.

Both pipelines use Flutter `3.44.4`, matching the development environment.

## Configuration

The workflows use the repository variable `API_BASE_URL` when it is set. The fallback value is:

```text
https://swp391-jgms-api.onrender.com/api
```

Set or update it under **Repository Settings → Secrets and variables → Actions → Variables**.

## Release flow

1. Push a feature branch and open a pull request into `main`.
2. Wait for the `CI` check to pass.
3. Merge the pull request.
4. The `Deploy` workflow verifies the code again, deploys GitHub Pages, and uploads the APK artifact.

## Rollback

To roll back the web application, open the successful `Deploy` workflow run for a known-good commit and re-run all jobs. For source rollback, revert the faulty commit through a pull request so CI verifies the rollback before deployment.

Google Play and App Store deployment are intentionally excluded because they require signing keys and store credentials. The generated APK is suitable for internal MVP testing.
