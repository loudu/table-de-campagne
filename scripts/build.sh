#!/bin/sh
# Construit la version autonome (web/index.html) à partir de la même source que l'artefact Claude.
set -e
cd "$(dirname "$0")/.."
{ cat scripts/entete.html; echo '<script src="firebase-config.js"></script>'; cat table_de_campagne.html; printf '\n</body></html>\n'; } > web/index.html
echo "web/index.html construit."
