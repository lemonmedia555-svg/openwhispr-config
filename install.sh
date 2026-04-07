#!/bin/bash
# =============================================================================
# OpenWhispr — Автоматическая установка и настройка
# Версия: 1.6.7
# Язык: русский, режим push-to-talk (fn)
# =============================================================================

set -e

echo "============================================"
echo "  OpenWhispr — Установка и настройка"
echo "============================================"
echo ""

# --- Определяем архитектуру ---
ARCH=$(uname -m)
echo "[1/5] Архитектура: $ARCH"

if [ "$ARCH" = "arm64" ]; then
    DMG_NAME="OpenWhispr-1.6.7-arm64.dmg"
else
    DMG_NAME="OpenWhispr-1.6.7.dmg"
fi

DMG_URL="https://github.com/OpenWhispr/openwhispr/releases/download/v1.6.7/$DMG_NAME"

# --- Скачиваем DMG ---
echo "[2/5] Скачиваю $DMG_NAME..."
curl -L -o /tmp/$DMG_NAME "$DMG_URL"
echo "  Скачано: /tmp/$DMG_NAME"

# --- Монтируем и устанавливаем ---
echo "[3/5] Устанавливаю в /Applications/..."
hdiutil attach /tmp/$DMG_NAME -nobrowse -quiet
cp -R "/Volumes/OpenWhispr/OpenWhispr.app" /Applications/
hdiutil detach "/Volumes/OpenWhispr" -quiet
echo "  Установлено: /Applications/OpenWhispr.app"

# --- Применяем конфигурацию ---
echo "[4/5] Применяю настройки..."

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_DATA="$HOME/Library/Application Support/open-whispr"
mkdir -p "$APP_DATA"

# Копируем .env
cp "$SCRIPT_DIR/env-config" "$APP_DATA/.env"
echo "  .env записан в $APP_DATA/.env"

# --- Запускаем приложение для инициализации ---
echo "[5/5] Запускаю OpenWhispr..."
open /Applications/OpenWhispr.app
sleep 4

# Применяем localStorage через CDP (если приложение поддерживает remote debugging)
# Для этого перезапускаем с отладочным портом
pkill -f "OpenWhispr" 2>/dev/null || true
sleep 2
open /Applications/OpenWhispr.app --args --remote-debugging-port=9222
sleep 4

# Получаем ID страницы
PAGE_ID=$(curl -s http://localhost:9222/json 2>/dev/null | python3 -c "
import json,sys
data=json.load(sys.stdin)
for d in data:
    if d.get('type')=='page' and 'panel' not in d.get('url','') and 'agent' not in d.get('url',''):
        print(d['id']); break
" 2>/dev/null)

if [ -n "$PAGE_ID" ] && command -v node &>/dev/null; then
    # Устанавливаем ws если нет
    npm list ws &>/dev/null || npm install ws --save-dev 2>/dev/null

    node -e "
    const WebSocket = require('ws');
    const ws = new WebSocket('ws://localhost:9222/devtools/page/$PAGE_ID');
    ws.on('open', () => {
        ws.send(JSON.stringify({
            id: 1,
            method: 'Runtime.evaluate',
            params: {
                expression: \`
                    localStorage.setItem('preferredLanguage', 'ru');
                    localStorage.setItem('dictationKey', 'GLOBE');
                    localStorage.setItem('activationMode', 'push');
                    localStorage.setItem('onboardingCompleted', 'true');
                    'OK'
                \`
            }
        }));
    });
    ws.on('message', (data) => {
        const msg = JSON.parse(data);
        if (msg.id === 1) { console.log('localStorage:', msg.result.result.value); ws.close(); }
    });
    setTimeout(() => process.exit(0), 3000);
    " 2>/dev/null && echo "  localStorage настроен"
fi

# Перезапускаем без отладки
pkill -f "OpenWhispr" 2>/dev/null || true
sleep 2
open /Applications/OpenWhispr.app

echo ""
echo "============================================"
echo "  УСТАНОВКА ЗАВЕРШЕНА!"
echo "============================================"
echo ""
echo "Настроено:"
echo "  • Язык диктовки: русский"
echo "  • Язык интерфейса: русский"
echo "  • Горячая клавиша: fn (Globe key)"
echo "  • Режим: push-to-talk (удержание fn)"
echo ""
echo "РУЧНЫЕ ШАГИ:"
echo "  1. System Settings → Privacy & Security → Microphone → OpenWhispr ✅"
echo "  2. System Settings → Privacy & Security → Accessibility → OpenWhispr ✅"
echo "  3. В Settings приложения вставьте Anthropic API Key"
echo ""
