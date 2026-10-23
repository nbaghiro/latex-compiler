FROM texlive/texlive:latest

# fswatch is for watch.sh; the base image has no watcher of its own
RUN apt-get update && \
    apt-get install -y fswatch && \
    rm -rf /var/lib/apt/lists/*

# No tlmgr step. texlive/texlive:latest is the full scheme and already carries fontspec, lato,
# raleway and collection-fontsrecommended; the only name the old install line asked for that the
# repository does not have is sourcesanspro, and that one miss made tlmgr exit 1 and fail the
# whole build. Nothing here uses it.

# \fontspec{Lato Light} resolves by family name through fontconfig, which does not look inside
# the texmf tree unless told to. TeX Live ships the config for exactly this; without it the run
# dies with "cannot find font Lato Light".
RUN cp "$(kpsewhich --var-value TEXMFVAR)/fonts/conf/texlive-fontconfig.conf" /etc/fonts/conf.d/09-texlive-fonts.conf 2>/dev/null || \
    cp /usr/local/texlive/*/texmf-var/fonts/conf/texlive-fontconfig.conf /etc/fonts/conf.d/09-texlive-fonts.conf; \
    fc-cache -fsv > /dev/null

WORKDIR /resume

CMD ["xelatex", "resume.tex"]
