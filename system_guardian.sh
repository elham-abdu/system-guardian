#!/bin/bash
# ===============================
# 🧩 System Guardian
# A Linux system health & maintenance tool
# ===============================

# Get current date and time
DATE=$(date +"%Y-%m-%d_%H-%M-%S")

# Path for the report file
REPORT="logs/report_$DATE.log"
# 1. CPU Usage
echo -e "\n🔹 CPU Usage:" | tee -a $REPORT
top -bn1 | grep "Cpu(s)" | awk '{print "CPU Load: " $2 + $4 "%"}' | tee -a $REPORT
# 2. Memory Usage
echo -e "\n🔹 Memory Usage:" | tee -a $REPORT
free -h | tee -a $REPORT
# 3. Disk Usage
echo -e "\n🔹 Disk Usage:" | tee -a $REPORT
df -h --total | grep total | tee -a $REPORT
# 4. Running Services Check
echo -e "\n🔹 Checking Key Services (Docker, Nginx, SSH):" | tee -a $REPORT

for service in docker nginx ssh; do
    if systemctl is-active --quiet $service; then
        echo "$service is ✅ running" | tee -a $REPORT
    else
        echo "$service is ❌ stopped" | tee -a $REPORT
    fi
done
# 5. Cleanup old logs (older than 7 days)
echo -e "\n🔹 Cleaning old logs..." | tee -a $REPORT
find logs/ -type f -name "*.log" -mtime +7 -exec rm {} \;
echo "Old logs older than 7 days removed." | tee -a $REPORT

# Make sure logs directory exists
mkdir -p logs

echo "==============================" | tee -a $REPORT
echo "📅 System Report - $DATE" | tee -a $REPORT
echo "==============================" | tee -a $REPORT
# 6. System Uptime
echo -e "\n🔹 System Uptime:" | tee -a $REPORT
uptime -p | tee -a $REPORT

echo -e "\n✅ Report saved to: $REPORT"
echo "=============================="
