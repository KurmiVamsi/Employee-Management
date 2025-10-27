@echo off
REM scripts\git_push.cmd - Initialize git, create GitHub repo and push the project (Windows cmd.exe)
REM Usage: git_push.cmd <repo-name> [public|private] [remote-name]

if "%1"=="" (
  echo Usage: %~n0 ^<repo-name^> [public^|private] [remote-name]
  exit /b 1
)
set "REPO=%~1"
set "VISIBILITY=%~2"
set "REMOTE=%~3"
if "%VISIBILITY%"=="" set "VISIBILITY=public"
if "%REMOTE%"=="" set "REMOTE=origin"

necho Checking for git...
git --version >nul 2>&1
if errorlevel 1 (
  echo Git not found. Install Git and retry: https://git-scm.com/downloads
  exit /b 1
)

necho Initializing local repository (if needed)...
if not exist .git (
  git init
  git branch -M main
) else (
  echo .git already exists. Skipping git init.
)

necho Staging files and committing...
git add .
ngit commit -m "Initial commit" >nul 2>&1 || (
  echo No changes to commit or commit failed. Continuing...
)

necho Trying GitHub CLI (gh)...
gh --version >nul 2>&1
if errorlevel 0 (
  echo Found gh. Creating repo using GitHub CLI...

  gh repo create %REPO% --%VISIBILITY% --source=. --remote=%REMOTE% --push --confirm
  if errorlevel 1 (
    echo gh failed to create the repo. You may need to authenticate: gh auth login
    goto MANUAL_INSTRUCTIONS
  ) else (
    echo Repository created and pushed via gh. Done.
    exit /b 0
  )
) else (
  echo gh CLI not found. Will try GitHub API if GITHUB_TOKEN is set, otherwise print manual instructions.
)

necho Checking for GITHUB_TOKEN environment variable...
if defined GITHUB_TOKEN (
  echo Using GITHUB_TOKEN to create repo via GitHub API (PowerShell)...
  if /I "%VISIBILITY%"=="private" (
    set "IS_PRIVATE=true"
  ) else (
    set "IS_PRIVATE=false"
  )
  powershell -Command "try { $body = @{ name = '%REPO%'; private = %IS_PRIVATE% } | ConvertTo-Json; $hdr = @{ Authorization = 'token ' + $env:GITHUB_TOKEN; 'User-Agent'='git_push_script' }; $resp = Invoke-RestMethod -Uri 'https://api.github.com/user/repos' -Method Post -Headers $hdr -Body $body -ContentType 'application/json'; Write-Output $resp.clone_url } catch { Write-Error \"GitHub API repo creation failed: $_\"; exit 1 }" > .git_repo_url 2> .git_repo_err
  if errorlevel 1 (
    echo Failed to create repo via GitHub API. See .git_repo_err for details.
    goto MANUAL_INSTRUCTIONS
  )
  set /p CLONE_URL=<.git_repo_url
  if "%CLONE_URL%"=="" (
    echo Failed to obtain clone URL from GitHub API response.
    goto MANUAL_INSTRUCTIONS
  )
  echo Created remote repo: %CLONE_URL%
  echo Adding remote %REMOTE% -> %CLONE_URL%
  git remote remove %REMOTE% >nul 2>&1 || rem ignore errors
  git remote add %REMOTE% %CLONE_URL%
  echo Pushing to %REMOTE%...
  git push -u %REMOTE% main
  if errorlevel 1 (
    echo git push failed. Please check your authentication and network.
    exit /b 1
  ) else (
    echo Push succeeded. Done.
    del .git_repo_url >nul 2>&1
    del .git_repo_err >nul 2>&1
    exit /b 0
  )
) else (
  :MANUAL_INSTRUCTIONS
  echo.
  echo Cannot create remote automatically.
  echo Option A: Install GitHub CLI and rerun this script: https://cli.github.com/
  echo Then run: gh auth login && %~nx0 %REPO% %VISIBILITY% %REMOTE%
  echo.
  echo Option B: Create a repo on GitHub.com manually, then run:
  echo   git remote add %REMOTE% https://github.com/<your-user>/%REPO%.git
  echo   git push -u %REMOTE% main
  exit /b 1
)

