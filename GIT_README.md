# GitHub Push Helper

This project provides a small helper script to initialize a git repository and push it to GitHub.

Prerequisites
- Git installed and available on PATH.
- (Recommended) GitHub CLI (`gh`) installed for a smooth experience OR a `GITHUB_TOKEN` set in environment variables for API-based creation.

Automatic method (recommended)
1. Open Windows cmd.exe and navigate to project root.
2. Run:
```
cd "C:\Users\vamsi\Spring Boot Projects\employeeManagement\employeeManagement"
scripts\git_push.cmd <repo-name> [public|private]
```
Example:
```
scripts\git_push.cmd employee-management-repo public
```

What the script does
- Initializes a git repository (if one does not exist).
- Makes an initial commit.
- Attempts to create a GitHub repo using `gh` (recommended).
- If `gh` is not available but `GITHUB_TOKEN` is set, uses the GitHub REST API to create the repo and pushes the code.
- If neither method is available, prints manual instructions to create the repo and push.

Manual method
1. Create a repository on GitHub.com.
2. Add remote and push:
```
git remote add origin https://github.com/<your-user>/<repo>.git
git push -u origin main
```

If you want, I can also:
- Add a GitHub Actions workflow for CI.
- Create a minimal `README.md` for the project describing how to run the app locally and in Kubernetes.

