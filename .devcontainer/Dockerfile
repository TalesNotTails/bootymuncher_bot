FROM node:25-trixie

# --- System tools -----------------------------------------------------------
RUN apt-get update && apt-get install -y \
      build-essential \
      curl \
      fd-find \
      git \
      ripgrep \
      unzip \
    && apt-get clean

# --- Neovim -----------------------------------------------------------------
# Installed from GitHub because the apt package is too old (0.10.x).
ARG NVIM_VERSION=0.11.5
RUN set -eux; \
    case "$(dpkg --print-architecture)" in \
      amd64) NVIM_ARCH=x86_64 ;; \
      arm64) NVIM_ARCH=arm64 ;; \
      *) echo "Unsupported architecture: $(dpkg --print-architecture)" >&2; exit 1 ;; \
    esac; \
    curl -fsSL -o /tmp/nvim.tar.gz \
      "https://github.com/neovim/neovim/releases/download/v${NVIM_VERSION}/nvim-linux-${NVIM_ARCH}.tar.gz"; \
    tar -C /opt -xzf /tmp/nvim.tar.gz; \
    ln -s "/opt/nvim-linux-${NVIM_ARCH}/bin/nvim" /usr/local/bin/nvim; \
    rm /tmp/nvim.tar.gz

ENV EDITOR="nvim"

<<<<<<< HEAD
# --- Global npm tools: language servers, linting, formatting, opencode ------
# TypeScript stays on 6: version 7 dropped `tsserver`, which
# typescript-language-server needs.
RUN npm install -g \
      eslint_d \
      opencode-ai \
      prettier \
      typescript@6 \
      typescript-language-server \
      vscode-langservers-extracted

# --- User setup -------------------------------------------------------------
# Everything below belongs to the non-root `node` user.
USER node

# Create the volume mount points now, so they aren't created as root later.
RUN mkdir -p \
      /home/node/.config/opencode \
      /home/node/.local/share/opencode \
      /home/node/.local/state

# Add the Neovim config and pre-install its plugins.
COPY --chown=node:node nvim /home/node/.config/nvim
=======
# Neovim config with ESLint/TypeScript LSP
COPY nvim /home/node/.config/nvim
ENV EDITOR="nvim ."
>>>>>>> origin/dev
RUN nvim --headless "+Lazy! sync" +qa || true

# Switch back so features (common-utils) install as root.
USER root
