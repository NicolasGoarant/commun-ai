#!/usr/bin/env bash
#
# envoyer_lettre.sh — Pilote Brevo via API depuis le terminal
#
# Usage : ./scripts/envoyer_lettre.sh
# Doit être lancé depuis la racine du projet (~/Documents/commun_ai)
#
# Workflow :
# 1. Charge la clé API Brevo depuis les credentials Rails chiffrés
# 2. Lit le HTML source (cid:n01_xxx)
# 3. Le réécrit en remplaçant les cid: par les URLs raw GitHub publiques
# 4. Crée une campagne via l'API Brevo
# 5. Propose : test à toi-même / envoi à la liste / abandon

set -e  # Arrêt sur première erreur

# ============================================================
# CONFIGURATION — À ADAPTER POUR CHAQUE NUMÉRO
# ============================================================

# Numéro de l'édition (sert à nommer les fichiers et la campagne en interne)
NUMERO="n01"
EDITION_LABEL="N°1 — Juin 2026"

# Fichier HTML source (version avec cid:)
HTML_SOURCE="lettres/lettre_${NUMERO}_juin_2026_brevo.html"

# Fichier HTML cible (avec URLs raw substituées, prêt à pousser à Brevo)
HTML_FINAL="lettres/lettre_${NUMERO}_juin_2026_FINAL.html"

# Objet du mail (ligne d'objet que verra le destinataire)
OBJET_MAIL="Pour ouvrir : 30 projets IA des collectivités françaises"

# Nom interne de la campagne (visible dans le dashboard Brevo)
NOM_CAMPAGNE="${EDITION_LABEL} — La lettre et le territoire"

# IDs Brevo (configurés une fois pour toutes, voir credentials Rails)
SENDER_ID=2          # Nicolas Goarant — commun.ai (à renommer plus tard)
LIST_ID=3            # commun-ai-lettre-mensuelle

# Email de test (où sera envoyé l'aperçu si tu choisis l'option 1)
EMAIL_TEST="nicolas.goarant35@gmail.com"

# URLs publiques des images (hébergées sur GitHub raw)
URL_BASE="https://raw.githubusercontent.com/NicolasGoarant/commun-ai/main/app/assets/images/lettre"
URL_CARTE="${URL_BASE}/n01_carte.png"
URL_SAINT_SAVIN="${URL_BASE}/n01_saint_savin.png"
URL_ESTONIE="${URL_BASE}/n01_estonie.png"

# ============================================================
# COULEURS POUR LES MESSAGES TERMINAL
# ============================================================

ROUGE='\033[0;31m'
VERT='\033[0;32m'
JAUNE='\033[1;33m'
BLEU='\033[0;34m'
GRAS='\033[1m'
RESET='\033[0m'

info()    { echo -e "${BLEU}ℹ${RESET}  $*"; }
succes()  { echo -e "${VERT}✓${RESET}  $*"; }
erreur()  { echo -e "${ROUGE}✗${RESET}  $*" >&2; }
attention() { echo -e "${JAUNE}⚠${RESET}  $*"; }
titre()   { echo -e "\n${GRAS}━━━ $* ━━━${RESET}\n"; }

# ============================================================
# 1. RÉCUPÉRATION DE LA CLÉ API BREVO
# ============================================================

titre "1. Chargement de la clé API Brevo"

BREVO_KEY=$(bin/rails runner "print Rails.application.credentials.brevo[:api_key]" 2>/dev/null)

if [ -z "$BREVO_KEY" ]; then
  erreur "Impossible de récupérer la clé Brevo depuis les credentials Rails."
  erreur "Vérifie que tu es bien à la racine du projet commun_ai."
  exit 1
fi

succes "Clé Brevo chargée (${#BREVO_KEY} caractères)."

# ============================================================
# 2. VÉRIFICATIONS PRÉLIMINAIRES
# ============================================================

titre "2. Vérifications préliminaires"

if [ ! -f "$HTML_SOURCE" ]; then
  erreur "Fichier HTML source introuvable : $HTML_SOURCE"
  exit 1
fi
succes "Fichier source trouvé : $HTML_SOURCE"

# Test ping API Brevo
HTTP_PING=$(curl -s -o /dev/null -w "%{http_code}" -X GET \
  "https://api.brevo.com/v3/account" \
  -H "api-key: $BREVO_KEY" \
  -H "accept: application/json")

if [ "$HTTP_PING" != "200" ]; then
  erreur "L'API Brevo répond avec HTTP $HTTP_PING (devrait être 200)."
  erreur "La clé API est peut-être invalide ou révoquée."
  exit 1
fi
succes "API Brevo accessible (HTTP 200)."

# Test des 3 URLs d'images
for URL in "$URL_CARTE" "$URL_SAINT_SAVIN" "$URL_ESTONIE"; do
  HTTP_IMG=$(curl -s -o /dev/null -w "%{http_code}" "$URL")
  if [ "$HTTP_IMG" != "200" ]; then
    erreur "Image inaccessible (HTTP $HTTP_IMG) : $URL"
    exit 1
  fi
done
succes "Les 3 images sont accessibles publiquement."

# ============================================================
# 3. SUBSTITUTION DES URLs D'IMAGES
# ============================================================

titre "3. Génération du HTML final"

cp "$HTML_SOURCE" "$HTML_FINAL"

sed -i "s|src=\"cid:n01_carte\"|src=\"$URL_CARTE\"|g" "$HTML_FINAL"
sed -i "s|src=\"cid:n01_saint_savin\"|src=\"$URL_SAINT_SAVIN\"|g" "$HTML_FINAL"
sed -i "s|src=\"cid:n01_estonie\"|src=\"$URL_ESTONIE\"|g" "$HTML_FINAL"

# Vérification : plus de cid: dans le fichier
RESTE_CID=$(grep -c "cid:" "$HTML_FINAL" || true)
if [ "$RESTE_CID" != "0" ]; then
  attention "$RESTE_CID occurrence(s) de 'cid:' restent dans le HTML. À vérifier."
fi

POIDS_HTML=$(stat -c%s "$HTML_FINAL")
succes "HTML final généré : $HTML_FINAL ($POIDS_HTML octets)"

# ============================================================
# 4. CRÉATION DE LA CAMPAGNE BREVO
# ============================================================

titre "4. Création de la campagne dans Brevo"

# Échapper le HTML pour insertion dans JSON (jq fait ça proprement)
if ! command -v jq &> /dev/null; then
  erreur "L'outil 'jq' n'est pas installé. Installer avec : sudo apt install jq"
  exit 1
fi

HTML_CONTENT=$(cat "$HTML_FINAL")

# Construction du payload JSON via jq pour éviter les problèmes d'échappement
PAYLOAD=$(jq -n \
  --arg name "$NOM_CAMPAGNE" \
  --arg subject "$OBJET_MAIL" \
  --arg html "$HTML_CONTENT" \
  --argjson sender_id "$SENDER_ID" \
  --argjson list_id "$LIST_ID" \
  '{
    name: $name,
    subject: $subject,
    sender: { id: $sender_id },
    type: "classic",
    htmlContent: $html,
    recipients: { listIds: [$list_id] }
  }')

# Envoi de la requête
REPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}" -X POST \
  "https://api.brevo.com/v3/emailCampaigns" \
  -H "accept: application/json" \
  -H "content-type: application/json" \
  -H "api-key: $BREVO_KEY" \
  -d "$PAYLOAD")

HTTP_CODE=$(echo "$REPONSE" | grep "HTTP_CODE:" | sed 's/HTTP_CODE://')
BODY=$(echo "$REPONSE" | sed '/HTTP_CODE:/d')

if [ "$HTTP_CODE" != "201" ]; then
  erreur "Échec de la création de la campagne (HTTP $HTTP_CODE)."
  erreur "Réponse Brevo :"
  echo "$BODY" | jq . 2>/dev/null || echo "$BODY"
  exit 1
fi

CAMPAIGN_ID=$(echo "$BODY" | jq -r '.id')
succes "Campagne créée avec l'ID : $CAMPAIGN_ID"

# ============================================================
# 5. CHOIX UTILISATEUR : QUOI FAIRE MAINTENANT ?
# ============================================================

titre "5. Action sur la campagne"

echo "La campagne est créée dans Brevo, mais pas encore envoyée."
echo ""
echo "  ${GRAS}1${RESET}) Envoyer un test à $EMAIL_TEST (recommandé en premier)"
echo "  ${GRAS}2${RESET}) Envoyer immédiatement à toute la liste (list_id $LIST_ID)"
echo "  ${GRAS}3${RESET}) Ne rien faire (la campagne reste en brouillon dans Brevo)"
echo ""
read -p "Ton choix (1/2/3) : " CHOIX

case "$CHOIX" in
  1)
    info "Envoi du test à $EMAIL_TEST..."

    TEST_PAYLOAD=$(jq -n \
      --arg email "$EMAIL_TEST" \
      '{ emailTo: [$email] }')

    TEST_REPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}" -X POST \
      "https://api.brevo.com/v3/emailCampaigns/$CAMPAIGN_ID/sendTest" \
      -H "accept: application/json" \
      -H "content-type: application/json" \
      -H "api-key: $BREVO_KEY" \
      -d "$TEST_PAYLOAD")

    TEST_HTTP=$(echo "$TEST_REPONSE" | grep "HTTP_CODE:" | sed 's/HTTP_CODE://')
    TEST_BODY=$(echo "$TEST_REPONSE" | sed '/HTTP_CODE:/d')

    if [ "$TEST_HTTP" = "204" ]; then
      succes "Test envoyé à $EMAIL_TEST. Vérifie ta boîte (et tes spams)."
      info "La campagne reste en brouillon. Tu peux relancer ce script pour envoyer pour de vrai."
    else
      erreur "Échec de l'envoi test (HTTP $TEST_HTTP)."
      echo "$TEST_BODY" | jq . 2>/dev/null || echo "$TEST_BODY"
    fi
    ;;

  2)
    attention "Tu vas envoyer à TOUTE la liste $LIST_ID. Confirme."
    read -p "Tape 'OUI' en majuscules pour confirmer : " CONFIRM

    if [ "$CONFIRM" != "OUI" ]; then
      info "Envoi annulé. La campagne reste en brouillon."
      exit 0
    fi

    info "Envoi immédiat de la campagne $CAMPAIGN_ID..."

    SEND_REPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}" -X POST \
      "https://api.brevo.com/v3/emailCampaigns/$CAMPAIGN_ID/sendNow" \
      -H "accept: application/json" \
      -H "api-key: $BREVO_KEY")

    SEND_HTTP=$(echo "$SEND_REPONSE" | grep "HTTP_CODE:" | sed 's/HTTP_CODE://')
    SEND_BODY=$(echo "$SEND_REPONSE" | sed '/HTTP_CODE:/d')

    if [ "$SEND_HTTP" = "204" ]; then
      succes "Campagne envoyée à la liste $LIST_ID !"
      info "Tu peux vérifier les statistiques sur https://app.brevo.com/camp/lists/$CAMPAIGN_ID"
    else
      erreur "Échec de l'envoi (HTTP $SEND_HTTP)."
      echo "$SEND_BODY" | jq . 2>/dev/null || echo "$SEND_BODY"
    fi
    ;;

  3)
    info "Campagne créée mais non envoyée. ID : $CAMPAIGN_ID"
    info "Tu peux la retrouver et l'envoyer manuellement dans l'UI Brevo plus tard."
    ;;

  *)
    erreur "Choix non reconnu. La campagne reste en brouillon."
    ;;
esac

echo ""
titre "Terminé"
