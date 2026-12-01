FROM nvcr.io/nvidia/isaac-sim:5.1.0

USER root

# Keep the simulator's upstream UID/GID; match these in the Coder pod.
# hadolint ignore=DL3008
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates curl git openssh-client passwd procps \
    && rm -rf /var/lib/apt/lists/* \
    && install -d -o 1234 -g 1234 /home/coder \
    && usermod --home /home/coder isaac-sim

ENV HOME=/home/coder \
    NVIDIA_DRIVER_CAPABILITIES=all

WORKDIR /home/coder
USER 1234:1234

# Coder supplies its agent command; do not launch Isaac Sim at pod startup.
ENTRYPOINT []
CMD ["/bin/bash"]
