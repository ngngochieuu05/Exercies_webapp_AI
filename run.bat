@echo off
rem Chay backend Java (Spring Boot) voi bien moi truong tu .env o thu muc goc.
setlocal
cd /d "%~dp0"
rem Uu tien JDK 17 neu co (JAVA_HOME cua may co the tro toi thu muc khong ton tai).
if exist "C:\Program Files\Eclipse Adoptium\jdk-17.0.21.9-hotspot\bin\java.exe" set "JAVA_HOME=C:\Program Files\Eclipse Adoptium\jdk-17.0.21.9-hotspot"
if not exist "%JAVA_HOME%\bin\java.exe" (
  echo JAVA_HOME khong hop le: "%JAVA_HOME%". Cai JDK 17 hoac sua JAVA_HOME.
  exit /b 1
)
if not exist ".env" (
  echo Thieu file .env o %cd% - xem .env.example
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-Content .env | ForEach-Object { if ($_ -match '^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$') { [Environment]::SetEnvironmentVariable($matches[1], $matches[2].Trim().Trim([char]34), 'Process') } }; Set-Location backend; & .\mvnw.cmd spring-boot:run; exit $LASTEXITCODE"
