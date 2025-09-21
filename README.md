# CTF Challenge - Dockerized Application

This is a complete CTF challenge setup with a Python Flask backend, HTML/JS frontend, and load balancing.

## Architecture

- **3 Backend instances** (Python Flask with Gunicorn)
- **1 Load balancer** (Nginx with least-connections balancing)
- **1 Frontend** (Static HTML served by Nginx)

## Quick Start

1. **Prerequisites**: Docker and Docker Compose installed

2. **Deploy**:
```bash
   chmod +x deploy.sh
   ./deploy.sh deploy
```

3. **Others**
```bash
    ./deploy.sh setup    # Create directory structure
    ./deploy.sh deploy   # Build and deploy all services
    ./deploy.sh test     # Test the deployment
    ./deploy.sh status   # Check service health
    ./deploy.sh logs     # Show service logs
    ./deploy.sh cleanup  # Stop and clean up
```