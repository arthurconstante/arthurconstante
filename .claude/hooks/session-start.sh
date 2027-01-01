#!/bin/bash
# Instala o RTK (https://github.com/rtk-ai/rtk) em sessões na nuvem do Claude Code.
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

# Versão fixa: o proxy das sessões na nuvem bloqueia a consulta da versão mais
# recente que o install.sh faz. Para atualizar, mude aqui ou defina RTK_VERSION.
export RTK_VERSION="${RTK_VERSION:-v1.4.0}"

bin_dir="${RTK_INSTALL_DIR:-$HOME/.local/bin}"
original_path="$PATH"
export PATH="$bin_dir:$PATH"

# A saída vai para stderr: o stdout deste hook entra no contexto do Claude.
if ! command -v rtk >/dev/null 2>&1; then
  curl -fsSL --retry 3 https://raw.githubusercontent.com/rtk-ai/rtk/refs/heads/master/install.sh | sh >&2
fi

if ! PATH="$original_path" command -v rtk >/dev/null 2>&1; then
  # CLAUDE_ENV_FILE só vale para os comandos Bash; o link deixa o rtk
  # visível também para o hook PreToolUse.
  ln -sf "$bin_dir/rtk" /usr/local/bin/rtk || true
  if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
    echo "export PATH=\"$bin_dir:\$PATH\"" >> "$CLAUDE_ENV_FILE"
  fi
fi
