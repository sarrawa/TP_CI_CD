#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"     # ex. ghcr.io/sarrawa/tp_ci_cd@sha256:...
COMMIT="$2"    # SHA complet du commit fusionné
NAME="application-tp"
PORT=8081
STATE="$HOME/.deploy-state"
mkdir -p "$STATE"

# Conserver la version actuellement en service (pour le retour arrière)
if [ -f "$STATE/current_image" ]; then
  cp "$STATE/current_image" "$STATE/previous_image"
  cp "$STATE/current_commit" "$STATE/previous_commit"
  echo "Version précédente conservée : $(cat "$STATE/previous_image")"
fi

docker pull "$IMAGE"
docker rm -f "$NAME" >/dev/null 2>&1 || true
docker run -d --name "$NAME" --restart unless-stopped \
  -p "$PORT:8000" -e APP_COMMIT="$COMMIT" "$IMAGE"

# Attendre /health (30 s maximum)
ok=0
for i in $(seq 1 15); do
  if curl -fs "http://localhost:$PORT/health" >/dev/null; then ok=1; break; fi
  sleep 2
done
if [ "$ok" -ne 1 ]; then
  echo "ERREUR : /health ne répond pas"
  docker logs "$NAME"
  exit 1
fi

# Vérifier que la version en ligne est bien le commit attendu
VERSION=$(curl -fs "http://localhost:$PORT/version")
echo "Réponse /version : $VERSION"
echo "$VERSION" | grep -q "$COMMIT" || { echo "ERREUR : version inattendue"; exit 1; }

echo "$IMAGE" > "$STATE/current_image"
echo "$COMMIT" > "$STATE/current_commit"
echo "Déploiement réussi"