#!/data/data/com.termux/files/usr/bin/sh
# Instala o ocb (fork com suporte a Termux) no Termux, Android arm64.
# Uso:
#   curl -fsSL https://raw.githubusercontent.com/deivid22srk/ocb-termux/main/install-termux.sh | sh
set -eu

REPO="deivid22srk/ocb-termux"
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
TOTAL=5

# Barra de progresso: passo atual, porcentagem e o que está fazendo.
# Ex.: [2/5] [████████░░░░░░░░░░░░] 40%  Dependências (pkg)
step() {
  n="$1"; label="$2"
  pct=$((n * 100 / TOTAL))
  filled=$((pct / 5))
  bar=""
  i=0
  while [ "$i" -lt 20 ]; do
    if [ "$i" -lt "$filled" ]; then bar="${bar}█"; else bar="${bar}░"; fi
    i=$((i + 1))
  done
  printf '\n[%s/%s] [%s] %s%%  %s\n' "$n" "$TOTAL" "$bar" "$pct" "$label"
}

step 1 "Verificando o aparelho"
if [ ! -d "$PREFIX" ] || [ -z "${TERMUX_VERSION:-}" ]; then
  echo "ocb: isto é para o Termux (Android). PREFIX=$PREFIX" >&2
  exit 1
fi
arch="$(uname -m)"
case "$arch" in
  aarch64|arm64) echo "    Android arm64 ($arch), Termux $TERMUX_VERSION — ok" ;;
  *) echo "ocb: só Android arm64 por enquanto (o teu é $arch)" >&2; exit 1 ;;
esac

step 2 "Dependências (pkg)"
# curl/git/sqlite: usados pelo ocb; termux-api: clipboard e abrir links;
# util-linux: flock (guarda dos comandos); procps: pgrep; ripgrep: busca rápida.
# A saída do pkg fica visível: é o progresso real do apt (download/instalação).
pkg install -y curl git sqlite termux-api util-linux procps ripgrep tar gzip

step 3 "Baixando o ocb mais recente (android-arm64)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
url="https://github.com/$REPO/releases/latest/download/ocb-termux-android-arm64.tar.gz"
curl -fL --retry 3 --progress-bar -o "$tmp/ocb.tar.gz" "$url"
tar -xzf "$tmp/ocb.tar.gz" -C "$tmp"
echo "    Download concluído ($(du -h "$tmp/ocb.tar.gz" | cut -f1))"

step 4 "Instalando em $PREFIX/bin/ocb"
install -m 755 "$tmp/ocb" "$PREFIX/bin/ocb"
echo "    Instalado ($(du -h "$PREFIX/bin/ocb" | cut -f1))"

step 5 "Testando"
"$PREFIX/bin/ocb" --version || "$PREFIX/bin/ocb" --help | head -5

echo
echo "Pronto. Roda:  ocb"
echo "Na primeira vez, digita /connect dentro dele para ligar um provedor."
echo "Clipboard/links usam o app Termux:API (instala da mesma loja do Termux)."
