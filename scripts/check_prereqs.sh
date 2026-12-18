#!/usr/bin/env bash
# Checks that this machine is ready to run the Local Security Expert.
# Usage: ./scripts/check_prereqs.sh
# It only reads information. It changes nothing on your system.

pass=0; warn=0; fail=0
ok()   { printf '  [ OK ]  %s\n' "$1"; pass=$((pass+1)); }
wrn()  { printf '  [WARN]  %s\n' "$1"; warn=$((warn+1)); }
bad()  { printf '  [FAIL]  %s\n' "$1"; fail=$((fail+1)); }

echo "Local Security Expert: prerequisite check"
echo

echo "System"
if [ -r /etc/os-release ]; then . /etc/os-release; ok "OS: ${PRETTY_NAME}"; else wrn "Cannot read /etc/os-release"; fi
[ "$(uname -m)" = "x86_64" ] && ok "CPU architecture: x86_64" || wrn "CPU architecture: $(uname -m) (guide is tested on x86_64)"

ram_gb=$(awk '/MemTotal/ {printf "%d", $2/1024/1024}' /proc/meminfo)
if   [ "$ram_gb" -ge 15 ]; then ok "RAM: ${ram_gb} GB (16 GB recommended)"
elif [ "$ram_gb" -ge 8 ];  then wrn "RAM: ${ram_gb} GB (works, 16 GB recommended)"
else bad "RAM: ${ram_gb} GB (need at least 8 GB)"; fi

disk_gb=$(df -BG --output=avail "$HOME" | tail -1 | tr -dc '0-9')
if [ "$disk_gb" -ge 20 ]; then ok "Free disk in \$HOME: ${disk_gb} GB (need 20 GB)"
else bad "Free disk in \$HOME: ${disk_gb} GB (need 20 GB)"; fi

echo
echo "GPU (optional but strongly recommended)"
if command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi >/dev/null 2>&1; then
    gpu=$(nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader | head -1)
    ok "NVIDIA GPU: ${gpu}"
    drv=$(nvidia-smi --query-gpu=driver_version --format=csv,noheader | head -1 | cut -d. -f1)
    [ "$drv" -ge 550 ] && ok "Driver ${drv} meets Ollama's minimum (550)" || bad "Driver ${drv} is older than 550"
else
    wrn "No working NVIDIA driver found. Ollama will run on CPU (much slower)."
fi

echo
echo "Software"
for tool in curl zstd git; do
    command -v "$tool" >/dev/null 2>&1 && ok "$tool installed" || bad "$tool missing: sudo apt install $tool"
done

if command -v python3 >/dev/null 2>&1; then
    pyv=$(python3 -c 'import sys; print("%d.%d" % sys.version_info[:2])')
    python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3,10) else 1)' \
        && ok "Python ${pyv} (need 3.10 or newer)" || bad "Python ${pyv} is too old (need 3.10 or newer)"
    python3 -c 'import venv, ensurepip' >/dev/null 2>&1 \
        && ok "python3-venv available" || bad "python3-venv missing: sudo apt install python3-venv"
else
    bad "python3 missing: sudo apt install python3"
fi

if command -v ollama >/dev/null 2>&1; then
    ok "Ollama installed: $(ollama --version 2>/dev/null | grep -o '[0-9][0-9.]*' | head -1)"
    if curl -fsS http://127.0.0.1:11434/api/version >/dev/null 2>&1; then
        ok "Ollama API answering on 127.0.0.1:11434"
    else
        bad "Ollama API not answering: sudo systemctl start ollama"
    fi
    for m in sec-vuln-reviewer sec-ir-expert sec-code-reviewer; do
        ollama list 2>/dev/null | grep -q "^${m}:" && ok "Model ${m} built" || wrn "Model ${m} not built yet (run ./scripts/create_models.sh)"
    done
else
    bad "Ollama missing: see docs/GUIDE.md step 4"
fi

echo
echo "Result: ${pass} ok, ${warn} warnings, ${fail} failures"
[ "$fail" -eq 0 ]
