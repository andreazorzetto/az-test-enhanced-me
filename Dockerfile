FROM registry.aquasec.com/microenforcer-basic:2022.4.818.13

# Set default value for AQUASEC_TARGET_ME environment variable
ENV AQUASEC_TARGET_ME=/mnt/aquasec

# Switch to root to install packages
USER root

# Install Python for simple HTTP server (Alpine Linux)
RUN apk add --no-cache python3

# Copy entrypoint script (as root) and ensure Unix line endings
COPY --chmod=755 entrypoint.sh /entrypoint.sh
# Ensure Unix line endings and executable permissions
RUN dos2unix /entrypoint.sh 2>/dev/null || sed -i 's/\r$//' /entrypoint.sh || true && \
    chmod 755 /entrypoint.sh && \
    chown root:root /entrypoint.sh

# Note: Running as root to allow folder copy operations
# Switch back to aqua user if needed after copy in entrypoint

# Expose health check port
EXPOSE 8080

# Set entrypoint
ENTRYPOINT ["/entrypoint.sh"]