#!/bin/bash


LOG_FILE="/var/log/record-uptime.log"
echo "service starting at $(date)" >> "$LOG_FILE"
uptime >> "$LOG_FILE"
