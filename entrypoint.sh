#!/bin/busybox sh

# Set the target directory from environment variable with default
TARGET_DIR="${AQUASEC_TARGET_ME:-/mnt/aquasec}"

echo "Starting entrypoint script..."
echo "Target directory for .aquasec: $TARGET_DIR"

# Create target directory if it doesn't exist
mkdir -p "$TARGET_DIR"

# Flag file to indicate copy completion
COPY_COMPLETE_FLAG="/tmp/aquasec_copy_complete"

# Function to copy .aquasec folder
copy_aquasec() {
    echo "Starting to copy .aquasec folder..."
    
    if [ -d "/.aquasec" ]; then
        echo "Found .aquasec folder, copying to $TARGET_DIR..."
        cp -r /.aquasec "$TARGET_DIR/"
        echo "Copy completed successfully"
        touch "$COPY_COMPLETE_FLAG"
    else
        echo "WARNING: .aquasec folder not found in root directory"
        # Still mark as complete to prevent health check from hanging
        touch "$COPY_COMPLETE_FLAG"
    fi
}

# Function to run health check server
run_health_check() {
    echo "Starting health check service on port 8080..."
    
    # Create a simple Python script for health check
    cat > /tmp/health_server.py << 'EOF'
#!/usr/bin/env python3
from http.server import HTTPServer, BaseHTTPRequestHandler
import os
import sys

COPY_COMPLETE_FLAG = "/tmp/aquasec_copy_complete"

class HealthCheckHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == '/health' or self.path == '/':
            if os.path.exists(COPY_COMPLETE_FLAG):
                self.send_response(200)
                self.send_header('Content-type', 'text/plain')
                self.end_headers()
                self.wfile.write(b'OK - Aquasec folder copy completed\n')
            else:
                self.send_response(503)
                self.send_header('Content-type', 'text/plain')
                self.end_headers()
                self.wfile.write(b'Service Unavailable - Copy in progress\n')
        else:
            self.send_response(404)
            self.send_header('Content-type', 'text/plain')
            self.end_headers()
            self.wfile.write(b'Not Found\n')
    
    def log_message(self, format, *args):
        # Suppress default logging, only log important messages
        if args[1] != '200':
            sys.stderr.write("%s - - [%s] %s\n" %
                            (self.address_string(),
                             self.log_date_time_string(),
                             format%args))

if __name__ == '__main__':
    server = HTTPServer(('0.0.0.0', 8080), HealthCheckHandler)
    print('Health check server running on port 8080...')
    server.serve_forever()
EOF

    python3 /tmp/health_server.py
}

# Start copy process in background
copy_aquasec &

# Start health check server (runs in foreground)
run_health_check