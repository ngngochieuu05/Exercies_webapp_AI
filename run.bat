@echo off
rem Start the Java backend from the project root, loading backend\.env.
setlocal DisableDelayedExpansion
set "PROJECT_ROOT=%~dp0"

if not exist "%PROJECT_ROOT%backend\mvnw.cmd" (
    echo Cannot find backend\mvnw.cmd.
    exit /b 1
)
if not exist "%JAVA_HOME%\bin\java.exe" (
    where java >nul 2>&1
    if errorlevel 1 (
        echo Java 17 is required. Install a JDK and set JAVA_HOME.
        exit /b 1
    )
)

if exist "%PROJECT_ROOT%backend\.env" (
    for /f "usebackq eol=# tokens=1,* delims==" %%A in ("%PROJECT_ROOT%backend\.env") do (
        if not "%%A"=="" set "%%A=%%B"
    )
) else (
    echo backend\.env not found. Using defaults from application.yml.
)

if not defined PORT set "PORT=8081"
echo Starting backend on port %PORT%...
cd /d "%PROJECT_ROOT%backend" || exit /b 1
call "%PROJECT_ROOT%backend\mvnw.cmd" spring-boot:run
exit /b %errorlevel%
