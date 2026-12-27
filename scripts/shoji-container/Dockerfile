# Isolated runtime for the shoji browser (WPE WebKit 2.54+, no Chrome).
# The upstream project supports Linux through Docker on distributions such as
# Fedora that do not ship WPE WebKit 2.54 in their official repositories.
#
# Build:
#   docker build -t shoji:0.4.0 scripts/shoji-container
#
# Runtime packages match the official upstream runtime stage; the binary is the
# checksum-verified upstream release v0.4.0 (Debian testing / glibc 2.43+).
FROM debian:testing AS fetch
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*
ARG SHOJI_VERSION=0.4.0
ARG SHOJI_SHA256=c2c52e4b74abd15f627c471d00ca740401f458fb8f82a830bc4f474db4bf00ba
RUN curl -fsSL -o /tmp/shoji.tar.gz \
      "https://github.com/kunalkushwaha/shoji/releases/download/v${SHOJI_VERSION}/shoji-${SHOJI_VERSION}-linux-x86_64.tar.gz" \
    && echo "${SHOJI_SHA256}  /tmp/shoji.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/shoji.tar.gz -C /tmp \
    && install -m 755 "/tmp/shoji-${SHOJI_VERSION}-linux-x86_64/shoji" /tmp/shoji

FROM debian:testing
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      libwpewebkit-2.0-1 libgles2 libpng16-16t64 shared-mime-info fonts-dejavu-core ca-certificates \
    && rm -rf /var/lib/apt/lists/*
# WebKit's own bubblewrap sandbox cannot create namespaces in an unprivileged
# container. The container boundary is the sandbox (same policy as upstream).
ENV WEBKIT_DISABLE_SANDBOX_THIS_IS_DANGEROUS=1
COPY --from=fetch /tmp/shoji /usr/local/bin/shoji
RUN chmod 755 /usr/local/bin/shoji && useradd --create-home shoji
USER shoji
WORKDIR /home/shoji
ENTRYPOINT ["shoji"]
CMD ["--headless"]
