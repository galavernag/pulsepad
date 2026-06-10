#!/bin/bash
# Pré-semeia a UrlBase do Prowlarr na primeira inicialização para que o
# roteamento por caminho (/prowlarr) do Traefik funcione sem stripprefix.
# Executado pelas imagens LinuxServer via /custom-cont-init.d antes do app
# subir. Se o config.xml já existe, nada é alterado.
CONFIG=/config/config.xml

if [ ! -f "$CONFIG" ]; then
    printf '<Config>\n  <UrlBase>/prowlarr</UrlBase>\n</Config>\n' > "$CONFIG"
    chown abc:abc "$CONFIG"
    echo "[prowlarr-init] config.xml criado com UrlBase=/prowlarr"
fi
