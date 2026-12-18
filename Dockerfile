FROM ubuntu:22.04 AS release
ARG DOBBSCOIN_VERSION=0.21.2
ARG DOBBSCOIN_SHA256=73e8588afaf1a23b99438a6c6364dd2452780e3108dca9de81b50227a0673d40
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl tar \
 && rm -rf /var/lib/apt/lists/* \
 && curl -fsSL --retry 3 -o /tmp/dobbscoin.tar.gz \
      "https://git.subgenius.finance/SubGeniusFinance/dobbscoin-source/releases/download/v${DOBBSCOIN_VERSION}/dobbscoin-v${DOBBSCOIN_VERSION}-x86_64-linux-gnu-daemon.tar.gz" \
 && echo "${DOBBSCOIN_SHA256}  /tmp/dobbscoin.tar.gz" | sha256sum -c - \
 && mkdir /tmp/dobbscoin \
 && tar -xzf /tmp/dobbscoin.tar.gz -C /tmp/dobbscoin \
 && install -m 0755 /tmp/dobbscoin/dobbscoin-v${DOBBSCOIN_VERSION}/bin/dobbscoind /tmp/dobbscoind \
 && install -m 0755 /tmp/dobbscoin/dobbscoin-v${DOBBSCOIN_VERSION}/bin/dobbscoin-cli /tmp/dobbscoin-cli \
 && install -m 0644 /tmp/dobbscoin/dobbscoin-v${DOBBSCOIN_VERSION}/COPYING /tmp/COPYING

FROM ubuntu:22.04
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates \
 && rm -rf /var/lib/apt/lists/* \
 && groupadd --gid 10001 dobbscoin \
 && useradd --uid 10001 --gid 10001 --home-dir /home/dobbscoin \
      --create-home --shell /usr/sbin/nologin dobbscoin \
 && install -d -o 10001 -g 10001 /var/lib/dobbscoin /etc/dobbscoin

COPY --from=release /tmp/dobbscoind /usr/local/bin/dobbscoind
COPY --from=release /tmp/dobbscoin-cli /usr/local/bin/dobbscoin-cli
COPY --from=release /tmp/COPYING /usr/share/doc/dobbscoin/COPYING
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 0755 /usr/local/bin/entrypoint.sh

USER 10001:10001
VOLUME ["/var/lib/dobbscoin"]
EXPOSE 19985/tcp
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["dobbscoind"]
