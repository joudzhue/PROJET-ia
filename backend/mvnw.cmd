@echo off
setlocal

set "JAVA_HOME=C:\Program Files\Zulu\zulu-21"
set "MAVEN_HOME=%~dp0..\.tools\apache-maven-3.9.16"
set "MAVEN_CMD=%MAVEN_HOME%\bin\mvn.cmd"
set "PATH=%JAVA_HOME%\bin;%MAVEN_HOME%\bin;%PATH%"

if not exist "%MAVEN_CMD%" (
  echo Apache Maven local introuvable: %MAVEN_CMD%
  exit /b 1
)

call "%MAVEN_CMD%" %*
