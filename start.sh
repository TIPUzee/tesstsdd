#!/bin/bash

# 1. Define a cleanup function
# This ensures that when the professor presses Ctrl+C, both servers shut down cleanly.
cleanup() {
    echo -e "\n[INFO] Stopping servers..."
    kill $BACKEND_PID $FRONTEND_PID 2>/dev/null
    wait $BACKEND_PID $FRONTEND_PID 2>/dev/null
    echo "[INFO] Both servers stopped gracefully."
    exit 0
}

# 2. Trap the SIGINT signal (Ctrl+C) and route it to the cleanup function
trap cleanup SIGINT

# 3. Get the absolute path to the directory containing this script (the root folder)
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "======================================"
echo "   Starting Django & Angular Servers  "
echo "======================================"

# --- Start Django Backend ---
if [ -d "$ROOT_DIR/backend" ]; then
    echo "[INFO] Entering backend directory..."
    cd "$ROOT_DIR/backend" || exit
    
    # Check for the virtual environment
    if [ -f "venv/bin/activate" ]; then
        source venv/bin/activate
        echo "[INFO] Virtual environment activated."
        
        # Start Django in the background (&) and capture its Process ID (PID)
        python manage.py runserver &
        BACKEND_PID=$!
        echo "[INFO] Django started (PID: $BACKEND_PID)"
        
        # Deactivate to keep the script's environment clean for the frontend
        deactivate
    else
        echo "[ERROR] Virtual environment not found at backend/venv/bin/activate"
        exit 1
    fi
else
    echo "[ERROR] Backend folder not found in $ROOT_DIR!"
    exit 1
fi

echo "--------------------------------------"

# --- Start Angular Frontend ---
if [ -d "$ROOT_DIR/frontend" ]; then
    echo "[INFO] Entering frontend directory..."
    cd "$ROOT_DIR/frontend" || exit
    
    # Verify it's an Angular project
    if [ -f "angular.json" ]; then
        # Use npx to run ng serve. This prevents errors if the professor 
        # doesn't have the Angular CLI installed globally on their system.
        npx ng serve &
        FRONTEND_PID=$!
        echo "[INFO] Angular started (PID: $FRONTEND_PID)"
    else
        echo "[ERROR] angular.json not found! Is this an Angular project?"
        kill $BACKEND_PID 2>/dev/null # Clean up the backend before exiting
        exit 1
    fi
else
    echo "[ERROR] Frontend folder not found in $ROOT_DIR!"
    kill $BACKEND_PID 2>/dev/null
    exit 1
fi

echo "======================================"
echo " Servers are running in the background."
echo " Press [Ctrl+C] to stop both servers.  "
echo "======================================"

# Wait for the background processes to keep the shell script open
wait
