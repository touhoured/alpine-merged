FROM scratch
ARG TARGETARCH
ADD ${TARGETARCH}.tar.gz /
CMD ["/bin/sh"]
