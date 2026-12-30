# Mythos Readiness: Isolated Scanning Environment
# This container has the scanning tools pre-installed.
# Mount your source code read-only and scan without touching production.
#
# Run every command below from the repository root (the build needs scripts/).
#
# Build:  docker build -t mythos-scanner -f docker/Dockerfile .
# Run:    docker run -it --rm --network none -v /path/to/code:/code:ro mythos-scanner
#
# The --network none flag ensures the container cannot reach your production systems.
# With no network, these work as-is: trufflehog git file:///code --no-verification,
# bandit, eslint, and semgrep with rules you have saved locally (semgrep --config=auto
# needs the internet).
#
# Trivy and Grype need a vulnerability database. Download it first, with network access
# and no source code mounted, into a named volume:
#   docker run --rm -v mythos-cache:/home/scanner/.cache mythos-scanner \
#     sh -c "trivy filesystem --download-db-only && trivy filesystem --download-java-db-only && grype db update"
# Then scan offline (repeat the download at least weekly):
#   docker run -it --rm --network none -v mythos-cache:/home/scanner/.cache \
#     -v /path/to/code:/code:ro mythos-scanner
#   trivy filesystem --skip-db-update --skip-java-db-update --offline-scan /code
#   GRYPE_DB_AUTO_UPDATE=false GRYPE_DB_VALIDATE_AGE=false grype dir:/code
#
# npm audit, pip-audit and safety look packages up online, so they do not work with
# --network none. Run them where network access is acceptable.
#
# SECURITY NOTE: Tool versions are pinned below and the Trivy, Grype and TruffleHog
# downloads are checked against SHA-256 values. To update, change the version AND the
# checksums (published as *_checksums.txt on each GitHub release page). Versions and
# checksums last updated December 29, 2026.
#
# Do not go back to an older Trivy: version 0.69.4 was malicious (March 2026), and the
# project deleted the downloads for v0.27 through v0.69.1 afterwards. Details:
# https://www.stepsecurity.io/blog/trivy-compromised-a-second-time---malicious-v0-69-4-release

# Node.js 24 is supported until April 30, 2028. Ubuntu 24.04's own nodejs package is
# version 18, which is past end of life and too old for current ESLint.
FROM node:24-bookworm-slim AS node

FROM ubuntu:24.04

# Set by Docker BuildKit; amd64 and arm64 are supported.
ARG TARGETARCH=amd64

# Avoid interactive prompts during install
ENV DEBIAN_FRONTEND=noninteractive

# System dependencies (pinned to distro packages — updated via apt)
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    wget \
    git \
    jq \
    nmap \
    dnsutils \
    openssl \
    python3 \
    python3-pip \
    python3-venv \
    libstdc++6 \
    unzip \
    && rm -rf /var/lib/apt/lists/*

# Node.js and npm from the official image
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm && \
    ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx && \
    node --version && npm --version

# Python security tools (pinned versions)
RUN python3 -m pip install --no-cache-dir --break-system-packages \
    "semgrep==1.190.0" \
    "pip-audit==2.10.1" \
    "bandit==1.9.4" \
    "safety==3.8.1"

# Node.js security tools (pinned versions)
RUN npm install -g \
    "eslint@10.17.0" \
    "eslint-plugin-security@4.2.1"

# Trivy (pinned version, checksum verified)
# Release: https://github.com/aquasecurity/trivy/releases
ENV TRIVY_VERSION=0.77.0
RUN case "${TARGETARCH}" in \
      amd64) arch=64bit; sha=3f33e06f2c6b6b287de5b5dcfd0d901d0f58d96551bd7cb6d461ad17792e7d77 ;; \
      arm64) arch=ARM64; sha=f09233ab6d8cd95cf11182f90e87a05f2d0962154201b1fef8345fbb23048ee5 ;; \
      *) echo "Unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac && \
    curl -sSfL -o /tmp/trivy.deb \
    "https://github.com/aquasecurity/trivy/releases/download/v${TRIVY_VERSION}/trivy_${TRIVY_VERSION}_Linux-${arch}.deb" && \
    echo "${sha}  /tmp/trivy.deb" | sha256sum -c - && \
    dpkg -i /tmp/trivy.deb && \
    rm /tmp/trivy.deb && \
    trivy --version

# Grype (pinned version, checksum verified)
# Release: https://github.com/anchore/grype/releases
ENV GRYPE_VERSION=0.124.0
RUN case "${TARGETARCH}" in \
      amd64) sha=a14ce619a68fc75982b570516d111db5e330274607fc1712da9b36b8805bdba4 ;; \
      arm64) sha=766a85636ca37dc2bf9e357f8d39b11eddb169d026761a7dd57286f12555e463 ;; \
      *) echo "Unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac && \
    curl -sSfL -o /tmp/grype.deb \
    "https://github.com/anchore/grype/releases/download/v${GRYPE_VERSION}/grype_${GRYPE_VERSION}_linux_${TARGETARCH}.deb" && \
    echo "${sha}  /tmp/grype.deb" | sha256sum -c - && \
    dpkg -i /tmp/grype.deb && \
    rm /tmp/grype.deb && \
    grype version

# TruffleHog (pinned version via direct binary, checksum verified)
# Release: https://github.com/trufflesecurity/trufflehog/releases
ENV TRUFFLEHOG_VERSION=3.101.0
RUN case "${TARGETARCH}" in \
      amd64) sha=6e23e5a51c4be627243c31300c3b00f0aa8582d8de691c6be1d0a0b4e4108b67 ;; \
      arm64) sha=24238c8ce1fd697755db00a229378c629e1f99bef43649e26632e845c3dcf0ea ;; \
      *) echo "Unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac && \
    curl -sSfL -o /tmp/trufflehog.tar.gz \
    "https://github.com/trufflesecurity/trufflehog/releases/download/v${TRUFFLEHOG_VERSION}/trufflehog_${TRUFFLEHOG_VERSION}_linux_${TARGETARCH}.tar.gz" && \
    echo "${sha}  /tmp/trufflehog.tar.gz" | sha256sum -c - && \
    tar -xzf /tmp/trufflehog.tar.gz -C /usr/local/bin trufflehog && \
    chmod +x /usr/local/bin/trufflehog && \
    rm /tmp/trufflehog.tar.gz && \
    trufflehog --version

# Create non-root scanner user (with a cache directory it can write to)
RUN groupadd -r scanner && useradd -r -g scanner -m scanner && \
    install -d -o scanner -g scanner /home/scanner/.cache

# Mounted code belongs to another user ID; without this, git (and TruffleHog) refuse it
RUN git config --system --add safe.directory '*'

# Copy audit scripts into the image
COPY scripts/ /opt/mythos-scripts/
RUN chmod +x /opt/mythos-scripts/*.sh

# Working directory for mounted source code
WORKDIR /code

# Switch to non-root user
USER scanner

# Default to bash so you can run tools interactively
CMD ["/bin/bash"]
