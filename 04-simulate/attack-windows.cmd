@echo off
REM Step 3 (Windows attacker): type a WRONG password each time.
REM Both machines must reach each other (bridged or host-only).
set TARGET=ubuntu@192.168.1.20
for /L %%i in (1,1,4) do (
  echo Attempt %%i - enter a wrong password
  ssh -o PreferredAuthentications=password -o PubkeyAuthentication=no %TARGET%
)
echo Done. Check Kibana - Security - Alerts.
