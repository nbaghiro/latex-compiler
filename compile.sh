#!/bin/bash

# Usage: ./compile.sh [project-name] [main-file]
# Example: ./compile.sh resume resume.tex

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

# Extract filename without extension for PDF output
FILENAME="${MAIN_FILE%.tex}"

echo "🔨 Compiling $PROJECT/$MAIN_FILE..."

# Build Docker image if it doesn't exist
if ! docker images | grep -q latex-compiler; then
    echo "📦 Building LaTeX Docker image (first time only)..."
    docker-compose build
fi

# Compile the document.
#
# The run happens inside the container rather than in the mounted directory. xelatex writes
# .aux/.log/.out beside the source, and Docker Desktop's file sharing does not always keep up
# with that many writes: every few compiles the run dies on "I can't write on file `x.log'".
# Copying the sources in and only the PDF out makes it a single write, and leaves no build
# litter in the project. The copy out is a redirect, not cp, because after the host removes a
# file the container can still see the old directory entry and cp refuses with "File exists".
docker run --rm \
    -v $(pwd)/projects/$PROJECT:/src \
    latex-compiler-latex \
    sh -c "mkdir -p /b && cp /src/* /b/ 2>/dev/null; cd /b && \
           xelatex -interaction=nonstopmode '$MAIN_FILE'; st=\$?; \
           [ -f '/b/$FILENAME.pdf' ] && cat '/b/$FILENAME.pdf' > '/src/$FILENAME.pdf'; exit \$st"

# Check if compilation was successful
if [ -f "projects/$PROJECT/$FILENAME.pdf" ]; then
    echo "✅ Compiled successfully!"
    echo "📄 Output: projects/$PROJECT/$FILENAME.pdf"

    # Open PDF on macOS
    if [[ "$OSTYPE" == "darwin"* ]]; then
        open "projects/$PROJECT/$FILENAME.pdf"
    else
        echo "💡 Open projects/$PROJECT/$FILENAME.pdf to view your document"
    fi
else
    echo "❌ Compilation failed. Check the output above for errors."
    exit 1
fi
