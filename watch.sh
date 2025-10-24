#!/bin/bash

# Usage: ./watch.sh [project-name] [main-file]
# Example: ./watch.sh resume resume.tex

PROJECT=${1:-resume}
MAIN_FILE=${2:-"*.tex"}

# Find the main .tex file in the project directory
if [[ "$MAIN_FILE" == "*.tex" ]]; then
    MAIN_FILE=$(ls projects/$PROJECT/*.tex 2>/dev/null | head -n 1)
    if [[ -z "$MAIN_FILE" ]]; then
        echo "❌ No .tex file found in projects/$PROJECT/"
        exit 1
    fi
    MAIN_FILE=$(basename "$MAIN_FILE")
fi

# Extract filename without extension
FILENAME="${MAIN_FILE%.tex}"

echo "👀 Watching $PROJECT/$MAIN_FILE for changes..."
echo "Press Ctrl+C to stop"
echo ""

# Build Docker image if it doesn't exist
if ! docker images | grep -q latex-compiler; then
    echo "📦 Building LaTeX Docker image (first time only)..."
    docker-compose build
fi

# Function to compile
compile() {
    echo ""
    echo "🔄 Change detected at $(date +%H:%M:%S), recompiling..."

    # Compile using Docker
    docker run --rm \
        -v $(pwd)/projects/$PROJECT:/work \
        -w /work \
        latex-compiler-latex \
        xelatex -interaction=nonstopmode "$MAIN_FILE"

    if [ -f "projects/$PROJECT/$FILENAME.pdf" ]; then
        echo "✅ Compiled successfully!"
        # Clean up auxiliary files
        rm -f "projects/$PROJECT"/*.aux "projects/$PROJECT"/*.log "projects/$PROJECT"/*.out
    else
        echo "❌ Compilation failed"
    fi
}

# Initial compilation
echo "🔨 Initial compilation..."
compile

# Watch for changes using Docker-based fswatch
echo ""
echo "👀 Now watching for changes in projects/$PROJECT/..."
# Watch only .tex and .cls files, exclude PDF and aux files
docker run --rm -i \
    -v $(pwd)/projects/$PROJECT:/work \
    -w /work \
    latex-compiler-latex \
    bash -c "fswatch -o -e '.*\.pdf$' -e '.*\.aux$' -e '.*\.log$' -e '.*\.out$' . | while read; do echo 'CHANGE_DETECTED'; done" | \
    while read line; do
        compile
    done
