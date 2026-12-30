# Claude Code in a box. Built and started by ./cage.
FROM node:24-bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends git curl ca-certificates \
 && rm -rf /var/lib/apt/lists/* \
 && npm install -g @anthropic-ai/claude-code \
 && mkdir -p /home/node/.claude /workspace /opt/cage \
 && chown -R node:node /home/node/.claude /workspace

# The rules and the permission settings. The entrypoint copies them into the config volume on
# every start, so editing config/ and rebuilding is enough to change them.
COPY config/CLAUDE.md config/settings.json /opt/cage/
COPY entrypoint.sh /opt/cage/entrypoint.sh

# Not root. Claude Code and everything it runs is an ordinary user inside the box.
USER node
# Supply-chain defence: npm refuses packages published in the last 7 days.
RUN npm config set min-release-age=7 --location=user
# Every Claude setting, the sign-in included, lives in the mounted volume.
ENV CLAUDE_CONFIG_DIR=/home/node/.claude
WORKDIR /workspace
ENTRYPOINT ["/bin/sh", "/opt/cage/entrypoint.sh"]
CMD ["claude"]
