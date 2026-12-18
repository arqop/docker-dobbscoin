#!/bin/sh
set -eu
umask 077

read_secret() {
    secret_file="$1"
    if [ ! -r "$secret_file" ]; then
        echo "Required Docker secret is unavailable: $secret_file" >&2
        exit 1
    fi
    tr -d '\r\n' < "$secret_file"
}

rpc_user=$(read_secret /run/secrets/rpc_user)
rpc_password=$(read_secret /run/secrets/rpc_password)

cat > /etc/dobbscoin/dobbscoin.conf <<EOF
server=1
listen=1
discover=0
upnp=0
listenonion=0
port=19985
rpcport=19984
rpcbind=127.0.0.1
rpcbind=10.240.68.2
rpcallowip=127.0.0.1
rpcallowip=10.240.68.0/24
rpcuser=${rpc_user}
rpcpassword=${rpc_password}
printtoconsole=1
logtimestamps=1
EOF

unset rpc_user rpc_password
exec /usr/local/bin/"$@" -datadir=/var/lib/dobbscoin -conf=/etc/dobbscoin/dobbscoin.conf
