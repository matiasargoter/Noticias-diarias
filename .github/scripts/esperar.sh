#!/usr/bin/env bash
# Duerme hasta la próxima hora de envío (TZ=America/Santiago). Un job de GitHub muere a las
# 6 h, así que cada llamada duerme como máximo 345 min; el workflow encadena cinco tramos
# (28 h 45 min) y usa la salida `falta` para saltarse los que sobran.
# Uso: esperar.sh [HH:MM]
#   Sin argumento: L 19:29, Ma-J 18:59, V 14:59; domingo espera al lunes; sábado no espera.
set -euo pipefail
MAX=$((345 * 60))
DIA="today"
salida() { echo "falta=$1" >> "${GITHUB_OUTPUT:-/dev/null}"; }
if [ -n "${1:-}" ]; then
  OBJ="$1:00"
else
  case "$(date +%u)" in
    7)     OBJ="19:29:00"; DIA="tomorrow" ;;
    1)     OBJ="19:29:00" ;;
    2|3|4) OBJ="18:59:00" ;;
    5)     OBJ="14:59:00" ;;
    *)     echo "Sábado — sin espera."; salida false; exit 0 ;;
  esac
fi
ESPERA=$(( $(date -d "$DIA $OBJ" +%s) - $(date +%s) ))
if [ "$ESPERA" -le 0 ]; then
  echo "$(date +%T) CLT: la hora objetivo ($OBJ) ya llegó o pasó — se continúa."
  salida false
  exit 0
fi
TRAMO=$(( ESPERA < MAX ? ESPERA : MAX ))
echo "Ahora $(date +%T) CLT — faltan $((ESPERA / 60)) min para las $OBJ ($DIA); este tramo duerme $((TRAMO / 60)) min."
sleep "$TRAMO"
echo "Despierto a las $(date +%T) CLT."
if [ "$ESPERA" -gt "$MAX" ]; then salida true; else salida false; fi
