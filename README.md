# Create your local Security Expert model using Ollama

Three private AI security assistants that run **fully on your own computer** with [Ollama](https://ollama.com), plus a secure web chat UI built with [Gradio](https://www.gradio.app).

| Expert | Ollama model | Give it |
|---|---|---|
| Vulnerability Reviewer | `sec-vuln-reviewer` | Nmap, Nessus, OpenVAS, Trivy output, CVEs, SBOMs, pentest findings |
| Incident Response Expert | `sec-ir-expert` | auth.log, syslog, Windows events, firewall, EDR and cloud audit logs |
| Source Code Reviewer | `sec-code-reviewer` | Source code, Dockerfiles, Terraform, Kubernetes YAML |

![Local Security Expert web UI](docs/images/09-first-question.png)

## Features

* **100% local**: models, chats and uploaded files never leave your machine. Both Ollama and the UI listen on `127.0.0.1` only.
* **Specialist experts** built from Modelfiles with detailed system prompts (no fine tuning needed, rebuild in seconds).
* **File upload**: code, configs, logs, scan reports and PDFs (text is extracted with `pypdf`).
* **Streaming answers** with an optional **Deep reasoning** mode that shows the model's thinking in a collapsible box.
* **Prompt injection defenses**: random nonce tags around untrusted file content, system prompt rules, an output filter that removes images (blocks exfiltration through image URLs), sanitized HTML and strict upload limits.
* **Tested**: 11 automated tests for the security controls.

## Requirements (summary)

| | Minimum | Recommended |
|---|---|---|
| OS | 64-bit Linux (Ubuntu 24.04 or 26.04 LTS tested) | Ubuntu 26.04 LTS |
| RAM | 8 GB | 16 GB |
| GPU | None (CPU works, slowly) | NVIDIA with 12 GB VRAM (for example RTX 3060 12 GB), driver 550+ |
| Disk | 20 GB free | 50 GB SSD |
| Software | Ollama 0.30.0+, Python 3.10+, `python3-venv`, `zstd`, `curl`, `git` | Ollama 0.40.23, Python 3.14 |

Full details, with the reason for each number, are in the [step-by-step guide](docs/GUIDE.md#1-prerequisites-and-requirements).

## Quick start

```bash
# 1. System packages (zstd is required by the Ollama installer)
sudo apt update && sudo apt install -y curl git zstd python3 python3-venv

# 2. NVIDIA driver (GPU machines only), then reboot
sudo ubuntu-drivers install && sudo reboot

# 3. Ollama
curl -fsSL https://ollama.com/install.sh | sh

# 4. This project
git clone https://github.com/michaelolumidedavids/local-security-expert-ollama.git
cd local-security-expert-ollama
./scripts/check_prereqs.sh

# 5. Build the three experts (downloads qwen3.5:9b, about 6.6 GB)
./scripts/create_models.sh

# 6. Python environment and web UI
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
./scripts/start.sh
```

Open **http://127.0.0.1:7860**. New to this? Follow the **[step-by-step guide](docs/GUIDE.md)**, which explains every command and every file.

## Screenshots

| | |
|---|---|
| ![Prerequisite check](docs/images/01-prereq-check.png) | ![Building the experts](docs/images/02-create-models.png) |
| ![Home screen](docs/images/07-ui-home.png) | ![Deep reasoning answer](docs/images/09-first-question.png) |
| ![Localhost only](docs/images/08-localhost-only.png) | ![Tests passing](docs/images/05-tests.png) |

## Project layout

```
app/           Gradio web UI (app.py), settings (config.py), safe file loading (file_loader.py)
modelfiles/    The three expert Modelfiles
scripts/       check_prereqs.sh, create_models.sh, start.sh
samples/       Test inputs: scan report, auth.log, vulnerable code, prompt injection file
tests/         Security control tests (pytest)
docs/          Step-by-step guide and screenshots
```

## Run the tests

```bash
source .venv/bin/activate
pip install -r requirements-dev.txt
python -m pytest -v
```

## Security notes

* Never expose Ollama (`11434`) or the UI (`7860`) to a network. Use an SSH tunnel from other computers: `ssh -L 7860:127.0.0.1:7860 user@ai-machine`.
* AI output can be wrong. Confirm CVEs, versions and fixes against vendor advisories before acting.
* Only analyze systems and data you are authorized to work on.

## License

[MIT](LICENSE)
