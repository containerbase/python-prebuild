#--------------------------------------
# Ubuntu flavor
#--------------------------------------
ARG DISTRO=jammy

#--------------------------------------
# base images
#--------------------------------------
FROM ghcr.io/containerbase/ubuntu:22.04@sha256:a0b716734eb8e9685ff19798fd8a66c14d38b58ecc58a297e15adf5e10af012d AS build-jammy
FROM ghcr.io/containerbase/ubuntu:24.04@sha256:71ce974fca8456629225ce15108a7d8907a5a24da3afc1d45936d043dbf0d8eb AS build-noble


#--------------------------------------
# builder images
#--------------------------------------
FROM build-${DISTRO} AS builder


ENTRYPOINT [ "dumb-init", "--", "builder.sh" ]

COPY bin /usr/local/bin

RUN install-builder.sh
