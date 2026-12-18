"""Settings for the Security Assistant app. Change values here, not in app.py."""
import os

# Where Ollama listens. Keep it on localhost so the model API is never exposed.
OLLAMA_URL = os.getenv("SECAI_OLLAMA_URL", "http://127.0.0.1:11434")

# Where the web UI listens. 127.0.0.1 means only this computer can open it.
# Reach it from another machine with an SSH tunnel (see the guide), not by
# changing this to 0.0.0.0.
APP_HOST = os.getenv("SECAI_APP_HOST", "127.0.0.1")
APP_PORT = int(os.getenv("SECAI_APP_PORT", "7860"))

# Label shown in the UI -> Ollama model name created by create_models.sh
ROLES = {
    "Vulnerability Reviewer": "sec-vuln-reviewer",
    "Incident Response Expert": "sec-ir-expert",
    "Source Code Reviewer": "sec-code-reviewer",
}
DEFAULT_ROLE = "Vulnerability Reviewer"

# Upload limits. They protect memory, the model's context window and you.
MAX_UPLOAD_MB = 10
MAX_PDF_PAGES = 100
MAX_CHARS_PER_FILE = 40_000      # about 10,000 tokens
MAX_CHARS_PER_MESSAGE = 80_000   # all files in one message together

# How much conversation text to send back to the model each turn.
# The Modelfiles set num_ctx 32768 tokens, which is roughly 100,000 characters.
# We stay below that to leave room for the answer.
HISTORY_CHAR_BUDGET = 90_000

# File types the upload button accepts.
TEXT_EXTENSIONS = {
    # source code
    ".py", ".js", ".mjs", ".cjs", ".ts", ".tsx", ".jsx", ".java", ".kt", ".cs",
    ".go", ".rs", ".rb", ".php", ".c", ".h", ".cpp", ".hpp", ".cc", ".swift",
    ".scala", ".sh", ".bash", ".ps1", ".sql", ".html", ".css", ".vue",
    # config and infrastructure as code
    ".json", ".yaml", ".yml", ".toml", ".ini", ".cfg", ".conf", ".xml",
    ".tf", ".hcl", ".dockerfile",
    # logs, reports, plain text
    ".log", ".txt", ".md", ".csv", ".tsv", ".nessus", ".sarif", ".jsonl",
}
PDF_EXTENSIONS = {".pdf"}
ALLOWED_EXTENSIONS = TEXT_EXTENSIONS | PDF_EXTENSIONS
