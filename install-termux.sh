#!/data/data/com.termux/files/usr/bin/sh
# Instala o ocb (fork com suporte a Termux) no Termux, Android arm64.
# Uso:
#   curl -fsSL https://raw.githubusercontent.com/deivid22srk/ocb-termux/main/install-termux.sh | sh
set -eu

REPO="deivid22srk/ocb-termux"
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"

if [ ! -d "$PREFIX" ] || [ -z "${TERMUX_VERSION:-}" ]; then
  echo "ocb: isto é para o Termux (Android). PREFIX=$PREFIX" >&2
  exit 1
fi

arch="$(uname -m)"
case "$arch" in
  aarch64|arm64) ;;
  *) echo "ocb: só Android arm64 por enquanto (o teu é $arch)" >&2; exit 1 ;;
esac

echo "==> Dependências (pkg)"
# curl/git/sqlite: usados pelo ocb; termux-api: clipboard e abrir links;
# util-linux: flock (guarda dos comandos); procps: pgrep; ripgrep: busca rápida.
pkg install -y curl git sqlite termux-api util-linux procps ripgrep tar gzip >/dev/null

echo "==> Baixando o ocb mais recente (android-arm64)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
url="https://github.com/$REPO/releases/latest/download/ocb-termux-android-arm64.tar.gz"
curl -fL --retry 3 -o "$tmp/ocb.tar.gz" "$url"
tar -xzf "$tmp/ocb.tar.gz" -C "$tmp"

echo "==> Instalando em $PREFIX/bin/ocb"
install -m 755 "$tmp/ocb" "$PREFIX/bin/ocb"

echo "==> Testando"
"$PREFIX/bin/ocb" --version || "$PREFIX/bin/ocb" --help | head -5

echo
echo "Pronto. Roda:  ocb"
echo "Na primeira vez, digita /connect dentro dele para ligar um provedor."
echo "Clipboard/links usam o app Termux:API (instala da mesma loja do Termux)."
