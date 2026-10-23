# LaTeX Compiler

Dockerized LaTeX compilation environment. No local LaTeX installation required.

## Prerequisites

- Docker Desktop

## Quick Start

```bash
# Make scripts executable
chmod +x compile.sh watch.sh

# Compile resume
./compile.sh resume

# Watch mode (auto-recompile on changes)
./watch.sh resume
```

First run downloads the Docker image and builds on top of it. It is a big one, about 9GB on
disk, because `texlive/texlive:latest` is the full scheme. Subsequent runs are instant.

## Usage

### Compile

```bash
./compile.sh [project-name] [optional-file.tex]
```

Examples:
```bash
./compile.sh resume                    # Compiles first .tex in projects/resume/
./compile.sh resume resume.tex         # Compiles projects/resume/resume.tex
./compile.sh letter cover-letter.tex   # Compiles projects/letter/cover-letter.tex
```

### Watch Mode

```bash
./watch.sh [project-name]
```

Auto-recompiles on file changes. Excludes PDF/log/aux files from watch to prevent loops. Press Ctrl+C to stop.

## Project Structure

```
latex-compiler/
├── Dockerfile                    # LaTeX environment (XeLaTeX)
├── docker-compose.yml           # Docker config
├── compile.sh                   # Compile script
├── watch.sh                     # Watch script with fswatch
└── projects/
    ├── resume/
    │   ├── resume.tex
    │   └── resume-openfont.cls
    └── [your-project]/
        └── *.tex
```

## The resume

`projects/resume/resume.tex` holds the preamble and the masthead by hand. Everything from the
EXPERIENCE banner down is generated, between these two markers:

```
% <<< generated from galleo/.local/founder/experience.mjs by resume/tex.mjs
% >>> end generated
```

The work history lives once, in `galleo/.local/founder/experience.mjs`, and is read by both this
resume and the LinkedIn profile copy, so the two cannot drift. To change a bullet, edit that file
and run:

```bash
cd ~/Documents/code/galleo/.local/founder/resume
./build.sh              # generate, compile, report how full the page is
./build.sh --install    # also copy to ~/Downloads and open it
```

Editing the generated block directly works until the next run, which overwrites it.

### Keeping it to one page

`resume-openfont.cls` takes a `compact` option. It is the same design, with the margins, the name,
the body size and the gaps between roles each tuned down; every length it changes is defined once
near the top of the class, so the two settings cannot drift apart. The resume passes it:

```latex
\documentclass[compact]{resume-openfont}
```

The other half is the bullets themselves. Each one is written to fit a single line at the
compact body size, which is about 125 characters, so a role costs one line per bullet and
nothing has to be cut to make the page. `./build.sh` prints the page fill after every compile
and fails if it spills onto a second page, so there is a number to tune against rather than a
guess. Seven roles and 41 bullets currently sit at 87 percent of one page.

### Checking the stylesheet has not drifted

`compact` is meant to be purely additive: every original length lives on in the `\else` branch,
so compiling with no options must still produce the original page. `./stylecheck.sh` proves it,
by compiling the committed `resume.tex` against the committed class and against the working-tree
class and diffing the rendered pages. One changed pixel fails it.

```bash
./stylecheck.sh
```

The check verifies itself: change a value in the `\else` branch and it fails, so a silent pass
means it is still looking.

## Adding Projects

```bash
mkdir projects/my-paper
cd projects/my-paper
# Add your .tex files
./compile.sh my-paper
```

Each project is isolated. Add custom `.cls`, `.sty`, images, etc. directly to project folders.

## Customization

### Add LaTeX Packages

Edit `Dockerfile`:
```dockerfile
RUN tlmgr install [package-name]
```

Rebuild:
```bash
docker-compose build --no-cache
```

### Per-Project Configuration

Projects are independent. Add any custom files (classes, styles, fonts) to the project directory.

## Technical Details

- **Compiler**: XeLaTeX (supports Unicode and modern fonts)
- **Base Image**: `texlive/texlive:latest`
- **File Watching**: `fswatch` (excludes `.pdf`, `.aux`, `.log`, `.out`)
- **Volume Mounting**: Projects mounted read-write at `/work`
- **Auto-cleanup**: Removes auxiliary files after compilation

## Troubleshooting

**Watch script keeps recompiling:**
- Fixed in latest version - PDF/aux files excluded from watch

**Ctrl+C doesn't stop watch:**
- Fixed in latest version - proper signal handling with `-i` flag

**Permission denied:**
```bash
chmod +x compile.sh watch.sh
```

**Build fails:**
```bash
docker-compose build --no-cache
```

## Current Projects

- **resume**: Professional single-column resume template with XeLaTeX fonts

## License

MIT
