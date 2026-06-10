# Media Server — Plex + Prowlarr + Overseerr + Transmission via Traefik

Stack de streaming de vídeos com todos os serviços atrás do Traefik,
acessíveis por caminho em `https://127.0.0.1`.

## Como subir

```bash
cp .env.example .env   # ajuste PUID/PGID/TZ se necessário
docker compose up -d
```

> O Traefik usa um certificado autoassinado padrão, então o navegador vai
> exibir um aviso de segurança — é esperado para `127.0.0.1`. Para usar um
> certificado próprio, coloque um arquivo de configuração dinâmica em
> `media-server/containers/traefik/` (o diretório já está montado e com
> watch habilitado).

## URLs

| Serviço      | URL                                  | Observação |
| ------------ | ------------------------------------ | ---------- |
| Traefik      | `https://127.0.0.1/`                 | Redireciona para o dashboard (`/dashboard/`) |
| Prowlarr     | `https://127.0.0.1/prowlarr`         | `UrlBase` semeada automaticamente no primeiro boot |
| Overseerr    | `https://127.0.0.1/overseerr`        | Ver limitação abaixo |
| Plex         | `https://127.0.0.1/plex/web`         | Ver observações abaixo |
| Transmission | `https://127.0.0.1/transmission/web` | A UI já vive nativamente nesse caminho |

## Estrutura de pastas

```
media-server/
├── containers/        # configurações/dados de cada container
│   ├── traefik/       # configs dinâmicas do Traefik (TLS etc.)
│   ├── prowlarr/
│   ├── overseerr/
│   ├── plex/
│   └── transmission/
├── media/
│   ├── movies/        # montada no Plex em /data/movies
│   ├── tv-shows/      # montada no Plex em /data/tv-shows
│   └── animes/        # montada no Plex em /data/animes
└── downloads/         # montada no Transmission em /downloads
    ├── complete/
    ├── incomplete/
    └── watch/         # .torrents colocados aqui são adicionados automaticamente
```

## Observações por serviço

### Overseerr (imagem atualizada)

A imagem antiga `sctx/overseerr` foi substituída aqui pela mantida pelo
LinuxServer.io: **`lscr.io/linuxserver/overseerr`**.

⚠️ O Overseerr **não suporta oficialmente** ser servido em subcaminho
(`/overseerr`). O Traefik está configurado com `stripprefix`, mas a UI pode
quebrar (assets carregados a partir de `/`). Por isso há um fallback de
acesso direto em **http://127.0.0.1:5055**. Se preferir uma alternativa
nativa que suporte subcaminho, considere o fork
[Jellyseerr](https://github.com/fallenbagel/jellyseerr) (`fallenbagel/jellyseerr`).

### Plex

- Acesse a UI web em `https://127.0.0.1/plex/web`.
- Os apps/clientes Plex (TV, celular) não falam com proxy por subcaminho;
  para eles a porta direta está exposta em **http://127.0.0.1:32400**.
- Na primeira execução, gere um token em <https://www.plex.tv/claim>
  (válido por 4 minutos) e coloque em `PLEX_CLAIM` no `.env` antes do
  primeiro `up`, para vincular o servidor à sua conta.
- Ao criar as bibliotecas, aponte para `/data/movies`, `/data/tv-shows`
  e `/data/animes`.

### Prowlarr

A `UrlBase=/prowlarr` é semeada na primeira inicialização pelo script
`media-server/containers/prowlarr-init/10-preseed-urlbase.sh` (executado
automaticamente pelas imagens LinuxServer via `/custom-cont-init.d`).
O Prowlarr completa o restante do `config.xml` (porta, API key etc.) no
primeiro boot, então o roteamento por caminho funciona sem `stripprefix`.
O `config.xml` gerado contém a API key e por isso **não é versionado**.

### Transmission

- A UI web do Transmission já é servida nativamente em
  `/transmission/web`, então o roteamento por caminho funciona sem ajustes.
- Defina `TRANSMISSION_USER`/`TRANSMISSION_PASS` no `.env` para proteger a UI.
- Downloads concluídos podem ser movidos para a biblioteca, montada no
  container em `/media` (`movies/`, `tv-shows/`, `animes/`).
- A porta de peers `51413` (TCP/UDP) é exposta em todas as interfaces para
  permitir conexões de entrada do BitTorrent.

## Segurança

Todas as portas HTTP estão vinculadas a `127.0.0.1`, então a stack só é
acessível localmente (exceto a porta de peers do Transmission). Para expor
na LAN, troque os binds `127.0.0.1:80:80` / `127.0.0.1:443:443` por
`80:80` / `443:443` no `docker-compose.yml`.
