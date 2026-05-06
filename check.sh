#!/bin/bash
# Server Health Check Script

# Цвета для вывода
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # Без цвета (сброс)
# Папка для логов и имя файла отчёта
LOG_DIR="/home/katana/health-logs"
REPORT_FILE="$LOG_DIR/report_$(date +%Y-%m-%d_%H-%M-%S).txt"

# Создаём папку для логов, если её нет
mkdir -p "$LOG_DIR"

# Сохраняем текущее время проверки
CURRENT_TIME=$(date "+%Y-%m-%d %H:%M:%S")

# Получаем информацию о том, сколько работает сервер
# Флаг -p делает вывод красивым (например: "up 2 days, 3 hours")
UPTIME_INFO=$(uptime -p)

# Выводим информацию на экран
echo "=== System Health Check ===" | tee -a "$REPORT_FILE"
echo "Time: $CURRENT_TIME" | tee -a "$REPORT_FILE"
echo "Uptime: $UPTIME_INFO" | tee -a "$REPORT_FILE"

# --- Проверка оперативной памяти (RAM) ---
# free -m выводит память в мегабайтах (удобно для скриптов)
# awk 'NR==2' берет только строку с физической памятью (Mem)
# {printf ...} собирает данные в одну понятную строку
RAM_INFO=$(free -m | awk 'NR==2{printf "Total: %s MB | Used: %s MB | Free: %s MB", $2, $3, $4}')

echo "" | tee -a "$REPORT_FILE"
echo "=== Memory Status ===" | tee -a "$REPORT_FILE"
echo "$RAM_INFO" | tee -a "$REPORT_FILE"

# --- Проверка места на диске ---
DISK_USAGE=$(df -h / | awk 'NR==2{print $5}' | sed 's/%//')

echo "" | tee -a "$REPORT_FILE"
echo "=== Disk Status ===" | tee -a "$REPORT_FILE"
echo "Root partition usage: ${DISK_USAGE}%" | tee -a "$REPORT_FILE"

# Проверяем, больше ли 90%
if [ "$DISK_USAGE" -gt 90 ]; then
    echo -e "${RED}🚨 CRITICAL: Disk usage is above 90%!${NC}" | tee -a "$REPORT_FILE"
elif [ "$DISK_USAGE" -gt 70 ]; then
    echo -e "${YELLOW}⚠️  WARNING: Disk usage is above 70%${NC}" | tee -a "$REPORT_FILE"
else
    echo -e "${GREEN}✅ Disk status: OK${NC}" | tee -a "$REPORT_FILE"
fi

# --- Проверка статуса SSH сервиса ---
# systemctl is-active возвращает "active" если сервис работает
SSH_STATUS=$(systemctl is-active ssh 2>/dev/null || echo "inactive")

echo "" | tee -a "$REPORT_FILE"
echo "=== Service Status ===" | tee -a "$REPORT_FILE"
echo "SSH Service: $SSH_STATUS" | tee -a "$REPORT_FILE"
