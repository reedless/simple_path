#!/bin/bash
# Deployment Script for CTF Challenge

echo "🎯 CTF Challenge Docker Deployment"
echo "=================================="

# Create directory structure
create_directories() {
    echo "📁 Creating directory structure..."
    mkdir -p backend frontend loadbalancer
    echo "✅ Directories created"
}

# Setup backend files
setup_backend() {
    echo "🐍 Setting up backend..."
    
    # Copy backend files
    cat > backend/requirements.txt << 'EOF'
Flask==2.3.3
gunicorn==21.2.0
Werkzeug==2.3.7
EOF

    # Update backend.py to include production setup
    echo "✅ Backend files ready"
}

# Setup frontend files
setup_frontend() {
    echo "🌐 Setting up frontend..."
    
    # Copy nginx config for frontend
    cat > frontend/nginx.conf << 'EOF'
server {
    listen 80;
    server_name localhost;
    
    location / {
        root /usr/share/nginx/html;
        index index.html;
        try_files $uri $uri/ /index.html;
        
        add_header X-Frame-Options "SAMEORIGIN" always;
        add_header X-Content-Type-Options "nosniff" always;
        add_header X-XSS-Protection "1; mode=block" always;
    }
    
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css text/xml text/javascript application/javascript application/json;
    
    location ~* \.(css|js|png|jpg|jpeg|gif|ico|svg)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
    
    error_page 404 /index.html;
    error_page 500 502 503 504 /index.html;
}
EOF

    echo "✅ Frontend files ready"
}

# Setup load balancer
setup_loadbalancer() {
    echo "⚖️ Setting up load balancer..."
    mkdir -p loadbalancer
    # Load balancer config is already created above
    echo "✅ Load balancer ready"
}

# Build and deploy
deploy() {
    echo "🚀 Building and deploying containers..."
    
    # Check if Docker is running
    if ! docker info > /dev/null 2>&1; then
        echo "❌ Docker is not running. Please start Docker first."
        exit 1
    fi

    # Build and start services
    docker-compose down --remove-orphans
    docker-compose build --no-cache
    docker-compose up -d
    
    echo "⏳ Waiting for services to be ready..."
    sleep 10
    
    # Check service health
    check_services
}

# Check service health
check_services() {
    echo "🔍 Checking service health..."
    
    # Check backends
    for port in 5001 5002 5003; do
        if curl -f -s http://localhost:$port/test > /dev/null; then
            echo "✅ Backend on port $port is healthy"
        else
            echo "❌ Backend on port $port is not responding"
        fi
    done
    
    # Check load balancer
    if curl -f -s http://localhost:8080/health > /dev/null; then
        echo "✅ Load balancer is healthy"
    else
        echo "❌ Load balancer is not responding"
    fi
    
    # Check frontend
    if curl -f -s http://localhost:3000/ > /dev/null; then
        echo "✅ Frontend is healthy"
    else
        echo "❌ Frontend is not responding"
    fi
}

# Show service URLs
show_urls() {
    echo ""
    echo "🌐 Service URLs:"
    echo "=================================="
    echo "Frontend:        http://localhost:3000"
    echo "Load Balancer:   http://localhost:8080"
    echo "Backend 1:       http://localhost:5001"
    echo "Backend 2:       http://localhost:5002"  
    echo "Backend 3:       http://localhost:5003"
    echo ""
    echo "Load Balancer Health: http://localhost:8080/health"
    echo "Load Balancer Status: http://localhost:8080/status"
    echo ""
    echo "🎯 Configure frontend to use: http://localhost:8080"
}

# Test the deployment
test_deployment() {
    echo "🧪 Testing deployment..."
    
    # Test load balancer
    echo "Testing load balancer..."
    response=$(curl -s -X POST http://localhost:8080 \
        -H "Content-Type: application/json" \
        -d '{"input": "imnotskynet /api/../hiddenflag"}')
    
    if echo "$response" | grep -q "aictf{FLAG}"; then
        echo "✅ Load balancer test passed!"
    else
        echo "❌ Load balancer test failed"
        echo "Response: $response"
    fi
}

# Clean up function
cleanup() {
    echo "🧹 Cleaning up..."
    docker-compose down --remove-orphans --volumes
    docker system prune -f
    echo "✅ Cleanup complete"
}

# Main execution
case "${1:-deploy}" in
    "setup")
        create_directories
        setup_backend
        setup_frontend  
        setup_loadbalancer
        ;;
    "deploy")
        deploy
        show_urls
        ;;
    "test")
        test_deployment
        ;;
    "status")
        check_services
        show_urls
        ;;
    "cleanup")
        cleanup
        ;;
    "logs")
        docker-compose logs -f
        ;;
    *)
        echo "Usage: $0 {setup|deploy|test|status|cleanup|logs}"
        echo ""
        echo "Commands:"
        echo "  setup   - Create directory structure and files"
        echo "  deploy  - Build and deploy all services"
        echo "  test    - Test the deployment"
        echo "  status  - Check service health and show URLs"
        echo "  cleanup - Stop services and clean up"
        echo "  logs    - Show service logs"
        ;;
esac