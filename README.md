# OpenWhispr — Настройка для macOS

Конфигурация приложения [OpenWhispr](https://github.com/OpenWhispr/openwhispr) для голосовой диктовки на русском языке.

## Что настроено

- **Язык диктовки**: русский
- **Язык интерфейса**: русский
- **Горячая клавиша**: fn (Globe key)
- **Режим активации**: push-to-talk (удержание fn — запись, отпустил — стоп)
- **AI-постобработка**: через Anthropic Claude (нужен API-ключ)

## Файлы

| Файл | Описание |
|------|----------|
| `env-config` | Переменные окружения для `.env` |
| `install.sh` | Скрипт автоматической установки |
| `localStorage-settings.json` | Настройки, которые хранятся в localStorage приложения |

## Установка

```bash
chmod +x install.sh
./install.sh
```

Скрипт скачает OpenWhispr v1.6.7, установит в `/Applications/`, применит все настройки.

## Ручные действия после установки

1. **Microphone** — System Settings → Privacy & Security → Microphone → OpenWhispr ✅
2. **Accessibility** — System Settings → Privacy & Security → Accessibility → OpenWhispr ✅
3. **API-ключ** — в Settings приложения вставить Anthropic API Key

## Требования

- macOS
- Xcode Command Line Tools (`xcode-select --install`)
