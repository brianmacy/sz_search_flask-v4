# Senzing search REST API (Flask).
#
# Built on a plain Debian base with the senzingsdk-runtime package from the
# Senzing apt repository, not on a Senzing-published image (those are for
# evaluation). Point BASE_IMAGE at your own patched base for production.
#
#   docker build --build-arg SENZING_ACCEPT_EULA=I_ACCEPT_THE_SENZING_EULA -t brian/sz_search_flask .

ARG BASE_IMAGE=debian:13-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
FROM ${BASE_IMAGE}

LABEL Name="brian/sz_search_flask" \
      Maintainer="brianmacy@gmail.com" \
      Version="DEV"

USER root

# Senzing runtime from the Senzing apt repository, the way the official
# senzing/senzingsdk-runtime image is built. Installing it means accepting the
# Senzing End User License Agreement
# (https://senzing.com/end-user-license-agreement/): the build stops unless
# SENZING_ACCEPT_EULA=I_ACCEPT_THE_SENZING_EULA. SENZING_VERSION pins the
# package; set it empty for the newest release.
ARG SENZING_ACCEPT_EULA
ARG SENZING_VERSION=4.5.0-26320
ARG SENZING_APT_REPOSITORY_NAME=senzingrepo_2.0.1-1_all.deb
ARG SENZING_APT_REPOSITORY_URL=https://senzing-production-apt.s3.amazonaws.com
RUN if [ "${SENZING_ACCEPT_EULA}" != "I_ACCEPT_THE_SENZING_EULA" ]; then \
        echo "ERROR: pass --build-arg SENZING_ACCEPT_EULA=I_ACCEPT_THE_SENZING_EULA to accept the Senzing EULA" >&2; exit 1; fi \
 && apt-get update \
 && apt-get -y install --no-install-recommends ca-certificates wget \
 && wget -qO "/tmp/${SENZING_APT_REPOSITORY_NAME}" "${SENZING_APT_REPOSITORY_URL}/${SENZING_APT_REPOSITORY_NAME}" \
 && apt-get -y install --no-install-recommends "/tmp/${SENZING_APT_REPOSITORY_NAME}" \
 && rm -f "/tmp/${SENZING_APT_REPOSITORY_NAME}" \
 && apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get -y install --no-install-recommends \
      libpq5 "senzingsdk-runtime${SENZING_VERSION:+=${SENZING_VERSION}}" \
 && apt-get -y clean \
 && rm -rf /var/lib/apt/lists/*

ENV LD_LIBRARY_PATH=/opt/senzing/er/lib

RUN apt-get update \
 && apt-get -y install --no-install-recommends python3 python3-flask python3-orjson \
 && apt-get -y clean \
 && rm -rf /var/lib/apt/lists/*

COPY sz_search_flask.py /app/

ENV PYTHONPATH=/opt/senzing/er/sdk/python
ENV LANGUAGE=C
ENV LC_ALL=C.UTF-8

USER 1001

WORKDIR /app
ENTRYPOINT ["/app/sz_search_flask.py"]
