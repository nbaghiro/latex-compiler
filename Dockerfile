FROM texlive/texlive:latest

# Install system dependencies (fswatch for file watching)
RUN apt-get update && \
    apt-get install -y fswatch && \
    rm -rf /var/lib/apt/lists/*

# Install font packages needed for the resume
RUN tlmgr update --self && \
    tlmgr install fontspec \
                  sourcesanspro \
                  raleway \
                  lato \
                  collection-fontsrecommended

WORKDIR /resume

# Default command
CMD ["xelatex", "resume.tex"]
