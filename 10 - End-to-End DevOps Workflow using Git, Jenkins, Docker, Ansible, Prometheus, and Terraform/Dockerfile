# ==============================================================================
# Hardened Production Dockerfile - Portfolio Web Application
# SAKEC DevSecOps Lab (CSLOR2VS301) - Experiment 10
# Student: Yash Waghdhare | Workstation: SAKEC-CYBER-PC11
# ==============================================================================

FROM nginx:1.27-alpine

LABEL maintainer="Yash Waghdhare <yash.waghdhare@sakec.ac.in>"
LABEL course="CSLOR2VS301-DevSecOps-Lab"
LABEL experiment="Experiment-10-End-to-End-Workflow"

# Remove default NGINX site configuration and inject hardened config
RUN rm -f /etc/nginx/conf.d/default.conf
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy application static web assets
WORKDIR /usr/share/nginx/html
COPY index.html ./index.html

EXPOSE 80

# Built-in Docker container health verification against /healthz
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget -q --spider http://127.0.0.1/healthz || exit 1

CMD ["nginx", "-g", "daemon off;"]
