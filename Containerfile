# SUG (so us guri) — imagem do sistema
# Base: Bazzite (Fedora atômico + KDE Plasma, pronto pra jogos, drivers AMD já inclusos).
# Tudo que é do SUG fica em system_files/ e build_files/build.sh.

FROM scratch AS ctx
COPY build_files /
COPY system_files /system_files

FROM ghcr.io/ublue-os/bazzite:stable

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    /ctx/build.sh

RUN bootc container lint
