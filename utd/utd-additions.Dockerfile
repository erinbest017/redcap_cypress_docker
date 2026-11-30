
# ---- UTD additions (appended to the upstream Dockerfile by utd/utd-prepare.sh) ----
USER root

# Packages for UTD-like validation: cron, ImageMagick, Ghostscript
RUN apt-get update && \
    apt-get install -y --no-install-recommends cron imagemagick ghostscript && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Allow ImageMagick to read PDFs (REDCap system checks) when the policy file exists
RUN if [ -f /etc/ImageMagick-6/policy.xml ]; then \
      sed -i 's/policy domain="coder" rights="none" pattern="PDF"/policy domain="coder" rights="read" pattern="PDF"/g' /etc/ImageMagick-6/policy.xml; \
    fi

# REDCap cron job
RUN echo "* * * * * $(command -v php) /var/www/html/cron.php >> /var/log/cron.log 2>&1" > /etc/cron.d/redcap_cron && \
    chmod 0644 /etc/cron.d/redcap_cron && \
    crontab /etc/cron.d/redcap_cron && \
    touch /var/log/cron.log

# Start cron (needs sudo: the base entrypoint drops to a non-root user), then the upstream entrypoint. If cron breaks startup, change back to ["/docker-entrypoint.sh"].
CMD ["sh", "-c", "sudo cron && /docker-entrypoint.sh"]
