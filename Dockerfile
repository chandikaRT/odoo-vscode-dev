FROM lscr.io/linuxserver/code-server:latest

USER root

# System dependencies
RUN apt-get update && apt-get install -y \
    python3 python3-pip python3-venv python3-dev \
    build-essential libxml2-dev libxslt1-dev libevent-dev \
    libsasl2-dev libldap2-dev libpq-dev libpng-dev libjpeg-dev \
    libffi-dev libssl-dev libtiff5-dev zlib1g-dev \
    libopenjp2-7-dev liblcms2-dev libwebp-dev \
    libharfbuzz-dev libfribidi-dev libxcb1-dev \
    git wget curl postgresql-client chromium \
    ca-certificates xz-utils \
    libnss3 libnspr4 libatk1.0-0 libatk-bridge2.0-0 libcups2 libdrm2 \
    libxkbcommon0 libxcomposite1 libxdamage1 libxfixes3 libxrandr2 \
    libgbm1 libasound2t64 libpango-1.0-0 libcairo2 libatspi2.0-0 \
    wkhtmltopdf \
    && rm -rf /var/lib/apt/lists/*

# Remove ALL Node
RUN apt-get update && \
    apt-get purge -y nodejs npm libnode* node-* || true && \
    apt-get autoremove -y && \
    find / -name "node" -o -name "npm" -o -name "npx" 2>/dev/null | \
    grep -E "(bin|local)" | xargs rm -f || true && \
    rm -rf /usr/lib/node_modules /usr/local/lib/node_modules \
           /opt/node* /root/.npm /home/*/.npm && \
    rm -rf /var/lib/apt/lists/*

# Install Node 20 to /opt/nodejs
ENV NODE_VERSION=20.18.0
ENV NODE_HOME=/opt/nodejs

RUN mkdir -p ${NODE_HOME} && \
    curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz" | \
    tar -xJf - -C ${NODE_HOME} --strip-components=1 && \
    update-alternatives --install /usr/bin/node node ${NODE_HOME}/bin/node 100 && \
    update-alternatives --install /usr/bin/npm npm ${NODE_HOME}/bin/npm 100 && \
    update-alternatives --install /usr/bin/npx npx ${NODE_HOME}/bin/npx 100 && \
    node --version && npm --version && \
    node --version | grep "v20" || (echo "ERROR: Wrong Node version!" && exit 1)

# Setup directories
RUN mkdir -p /config/.npm /home/abc/.npm-global /home/abc/.cache/ms-playwright \
    /config/data /config/extensions /config/.config /workspace && \
    chown -R abc:abc /config /home/abc /workspace

# Python venv
RUN python3 -m venv /opt/odoo-venv && \
    /opt/odoo-venv/bin/pip install --upgrade pip && \
    /opt/odoo-venv/bin/pip install \
    debugpy pylint flake8 black isort autopep8 pytest coverage \
    click-odoo click-odoo-contrib fastapi uvicorn requests odoo-client-lib

# Install Playwright as abc
USER abc

ENV HOME=/config
ENV XDG_DATA_HOME=/config/data
ENV XDG_CONFIG_HOME=/config/.config
ENV NPM_CONFIG_PREFIX=/home/abc/.npm-global
ENV NPM_CONFIG_CACHE=/config/.npm
ENV PLAYWRIGHT_BROWSERS_PATH=/home/abc/.cache/ms-playwright
ENV PATH="/home/abc/.npm-global/bin:/opt/nodejs/bin:/opt/odoo-venv/bin:$PATH"

# Verify Node and install packages
RUN echo "=== Verifying Node installation ===" && \
    which node && node --version && \
    which npm && npm --version && \
    echo "=== Installing global packages ===" && \
    npm install -g playwright@latest @anthropic-ai/claude-code && \
    echo "=== Installing Playwright browsers ===" && \
    npx playwright install chromium && \
    echo "=== Verifying installations ===" && \
    playwright --version

# VS Code extensions (installed from extensions.txt — single source of truth)
COPY extensions.txt /tmp/extensions.txt
RUN bash -c '\
    while IFS= read -r ext || [ -n "$ext" ]; do \
        [[ -z "$ext" || "$ext" == \#* ]] && continue; \
        echo "Installing $ext..." && \
        /app/code-server/bin/code-server \
            --user-data-dir /config/data \
            --extensions-dir /config/extensions \
            --install-extension "$ext" || true; \
    done < /tmp/extensions.txt'

USER root

# Create init directory if it doesn't exist and add our script
RUN mkdir -p /etc/cont-init.d && \
    echo '#!/usr/bin/with-contenv bash' > /etc/cont-init.d/01-node-path && \
    echo 'export PATH="/home/abc/.npm-global/bin:/opt/nodejs/bin:/opt/odoo-venv/bin:$PATH"' >> /etc/cont-init.d/01-node-path && \
    chmod +x /etc/cont-init.d/01-node-path

# Also add to bashrc for interactive shells
RUN echo 'export PATH="/home/abc/.npm-global/bin:/opt/nodejs/bin:/opt/odoo-venv/bin:$PATH"' >> /root/.bashrc && \
    echo 'export PATH="/home/abc/.npm-global/bin:/opt/nodejs/bin:/opt/odoo-venv/bin:$PATH"' >> /home/abc/.bashrc

ENV PATH="/home/abc/.npm-global/bin:/opt/nodejs/bin:/opt/odoo-venv/bin:$PATH"
ENV NODE_HOME=/opt/nodejs

RUN chown -R abc:abc /config /home/abc /workspace

EXPOSE 8443