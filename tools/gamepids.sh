#!/usr/bin/env bash
# Print PIDs of Nun Massacre processes running from the two LAB copies only (C:\Games\NunMassacre$NM-MP / -MP2; NM=116 = the 1.1.6 lab).
# Never by window title (browsers/editors) and never the user's own install, which may be running during tests.
powershell -NoProfile -Command "Get-Process -Name 'Nun Massacre' -ErrorAction SilentlyContinue | Where-Object { \$_.Path -like 'C:\Games\NunMassacre$NM-MP\*' -or \$_.Path -like 'C:\Games\NunMassacre$NM-MP2\*' } | ForEach-Object { \$_.Id }" | tr -d '\r'
