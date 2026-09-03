#!/usr/bin/env bash
# =============================================================================
# Hardened Meshtastic Field Node Setup Script
# Target hardware: RAK WisBlock 4631
# =============================================================================

set -e

# Predefined Config
REGION="EU_868"
LORA_PRESET="MEDIUM_FAST"
HOP_LIMIT=3
DEVICE_ROLE="TAK"
# !!!Set to false for final installation!!!
PRODUCTION_SERIAL_ENABLED=true

# Ensure all variables are supplied via environment
MISSING_VARS=()
[[ -z "$LONG_NAME" ]] && MISSING_VARS+=("LONG_NAME")
[[ -z "$SHORT_NAME" ]] && MISSING_VARS+=("SHORT_NAME")
[[ -z "$CHANNEL_NAME" ]] && MISSING_VARS+=("CHANNEL_NAME")
[[ -z "$PSK" ]] && MISSING_VARS+=("PSK")
[[ -z "$ADMIN_KEY" ]] && MISSING_VARS+=("ADMIN_KEY")
[[ -z "$BLUETOOTH_FIXED_PIN" ]] && MISSING_VARS+=("BLUETOOTH_FIXED_PIN")
[[ -z "$PORT" ]] && MISSING_VARS+=("PORT")

if [ ${#MISSING_VARS[@]} -ne 0 ]; then
  echo "ERROR: Missing deployment variables:"
  for var in "${MISSING_VARS[@]}"; do echo "  -> $var"; done
  exit 1
fi

wait_for_port() {
  local port="$1"
  echo "⏳ Waiting for device on $port to reboot and stabilize..."

  # Allow 15 seconds for the hardware to drop off the USB bus
  sleep 15

  # Increase loop to allow up to 60 seconds for Windows drivers to catch up
  for i in {1..30}; do
    # Try to fetch a simple setting. If it succeeds, the port is alive.
    # We route standard output and errors to /dev/null to keep the console clean.
    if meshtastic --port "$port" --get lora.region >/dev/null 2>&1; then
      echo "✅ Device on $port is online and responding."
      return 0
    fi
    sleep 2
  done

  echo "❌ ERROR: Timed out waiting for device on $port to respond."
  echo "   -> TROUBLESHOOTING:"
  echo "   -> 1. If using WSL, you must manually reattach the USB device using 'usbipd'."
  echo "   -> 2. Check Windows Device Manager to see if the RAK changed from $port to a new port."
  exit 1
}

echo -e "\n============================================="
echo " EXECUTING: Meshtastic Field Node Provisioning"
echo "============================================="
echo " Node Name: $LONG_NAME ($SHORT_NAME)"
echo "=============================================\n"

# ---------------------------------------------------------
# STEP 1: Write Configuration
# ---------------------------------------------------------

echo -e "\n[1/40] Writing lora.region configuration..."
meshtastic --port "$PORT" --set lora.region "$REGION" || true
wait_for_port "$PORT"

echo -e "\n[2/40] Writing owner configuration..."
meshtastic --port "$PORT" --set-owner "$LONG_NAME"
wait_for_port "$PORT"

echo -e "\n[3/40] Writing owner-short configuration..."
meshtastic --port "$PORT" --set-owner-short "$SHORT_NAME"
wait_for_port "$PORT"

echo -e "\n[4/40] Writing lora.modem_preset configuration..."
meshtastic --port "$PORT" --set lora.modem_preset "$LORA_PRESET"
wait_for_port "$PORT"

echo -e "\n[5/40] Writing lora.hop_limit configuration..."
meshtastic --port "$PORT" --set lora.hop_limit "$HOP_LIMIT"
wait_for_port "$PORT"

echo -e "\n[6/40] Writing lora.ignore_mqtt configuration..."
meshtastic --port "$PORT" --set lora.ignore_mqtt true
wait_for_port "$PORT"

echo -e "\n[7/40] Writing lora.config_ok_to_mqtt configuration..."
meshtastic --port "$PORT" --set lora.config_ok_to_mqtt false
wait_for_port "$PORT"

echo -e "\n[8/40] Writing device.role configuration..."
meshtastic --port "$PORT" --set device.role "$DEVICE_ROLE"
wait_for_port "$PORT"

echo -e "\n[9/40] Writing device.rebroadcast_mode configuration..."
meshtastic --port "$PORT" --set device.rebroadcast_mode LOCAL_ONLY
wait_for_port "$PORT"

echo -e "\n[10/40] Writing device.led_heartbeat_disabled configuration..."
meshtastic --port "$PORT" --set device.led_heartbeat_disabled true
wait_for_port "$PORT"

echo -e "\n[11/40] Writing device.node_info_broadcast_secs configuration..."
meshtastic --port "$PORT" --set device.node_info_broadcast_secs 3600
wait_for_port "$PORT"

echo -e "\n[12/40] Writing position.gps_mode configuration..."
meshtastic --port "$PORT" --set position.gps_mode ENABLED
wait_for_port "$PORT"

echo -e "\n[13/40] Writing position.gps_update_interval configuration..."
meshtastic --port "$PORT" --set position.gps_update_interval 30
wait_for_port "$PORT"

echo -e "\n[14/40] Writing position.position_broadcast_smart_enabled configuration..."
meshtastic --port "$PORT" --set position.position_broadcast_smart_enabled true
wait_for_port "$PORT"

echo -e "\n[15/40] Writing position.position_broadcast_secs configuration..."
meshtastic --port "$PORT" --set position.position_broadcast_secs 120
wait_for_port "$PORT"

echo -e "\n[16/40] Writing display.screen_on_secs configuration..."
meshtastic --port "$PORT" --set display.screen_on_secs 15
wait_for_port "$PORT"

echo -e "\n[17/40] Writing security.debug_log_api_enabled configuration..."
meshtastic --port "$PORT" --set security.debug_log_api_enabled false
wait_for_port "$PORT"

echo -e "\n[18/40] Writing mqtt.enabled configuration..."
meshtastic --port "$PORT" --set mqtt.enabled false
wait_for_port "$PORT"

echo -e "\n[19/40] Writing neighbor_info.enabled configuration..."
meshtastic --port "$PORT" --set neighbor_info.enabled false
wait_for_port "$PORT"

echo -e "\n[20/40] Writing telemetry.device_telemetry_enabled configuration..."
meshtastic --port "$PORT" --set telemetry.device_telemetry_enabled false
wait_for_port "$PORT"

echo -e "\n[21/40] Writing paxcounter.enabled configuration..."
meshtastic --port "$PORT" --set paxcounter.enabled false
wait_for_port "$PORT"

echo -e "\n[22/40] Writing range_test.enabled configuration..."
meshtastic --port "$PORT" --set range_test.enabled false
wait_for_port "$PORT"

echo -e "\n[23/40] Writing serial.enabled configuration..."
meshtastic --port "$PORT" --set serial.enabled false
wait_for_port "$PORT"

echo -e "\n[24/40] Writing remote_hardware.enabled configuration..."
meshtastic --port "$PORT" --set remote_hardware.enabled false
wait_for_port "$PORT"

echo -e "\n[25/40] Writing power.is_power_saving configuration..."
meshtastic --port "$PORT" --set power.is_power_saving false
wait_for_port "$PORT"

echo -e "\n[26/40] Writing canned_message.enabled configuration..."
meshtastic --port "$PORT" --set canned_message.enabled false
wait_for_port "$PORT"

echo -e "\n[27/40] Writing external_notification.enabled configuration..."
meshtastic --port "$PORT" --set external_notification.enabled false
wait_for_port "$PORT"

echo -e "\n[28/40] Writing channel name configuration..."
meshtastic --port "$PORT" --ch-set name "$CHANNEL_NAME" --ch-index 0
wait_for_port "$PORT"

echo -e "\n[29/40] Writing channel psk configuration..."
meshtastic --port "$PORT" --ch-set psk "base64:$PSK" --ch-index 0
wait_for_port "$PORT"

echo -e "\n[30/40] Writing channel uplink_enabled configuration..."
meshtastic --port "$PORT" --ch-set uplink_enabled false --ch-index 0
wait_for_port "$PORT"

echo -e "\n[31/40] Writing channel downlink_enabled configuration..."
meshtastic --port "$PORT" --ch-set downlink_enabled false --ch-index 0
wait_for_port "$PORT"

echo -e "\n[32/40] Writing channel module_settings.position_precision configuration..."
meshtastic --port "$PORT" --ch-set module_settings.position_precision 32 --ch-index 0
wait_for_port "$PORT"

echo -e "\n[33/40] Writing security.admin_channel_enabled configuration..."
meshtastic --port "$PORT" --set security.admin_channel_enabled false
wait_for_port "$PORT"

echo -e "\n[34/40] Writing security.admin_key reset configuration..."
meshtastic --port "$PORT" --set security.admin_key 0
wait_for_port "$PORT"

echo -e "\n[35/40] Writing security.admin_key configuration..."
meshtastic --port "$PORT" --set security.admin_key "base64:$ADMIN_KEY"
wait_for_port "$PORT"

echo -e "\n[36/40] Writing bluetooth.enabled configuration..."
meshtastic --port "$PORT" --set bluetooth.enabled true
wait_for_port "$PORT"

echo -e "\n[37/40] Writing bluetooth.mode configuration..."
meshtastic --port "$PORT" --set bluetooth.mode FIXED_PIN
wait_for_port "$PORT"

echo -e "\n[38/40] Writing bluetooth.fixed_pin configuration..."
meshtastic --port "$PORT" --set bluetooth.fixed_pin "$BLUETOOTH_FIXED_PIN"
wait_for_port "$PORT"

# ---------------------------------------------------------
# STEP 2: Create backup of current configuration
# ---------------------------------------------------------

BACKUP_FILE="backup_field_${LONG_NAME// /_}_$(date +%Y%m%d_%H%M%S).txt"
echo -e "\n[*] Preserving deployment backup file -> $BACKUP_FILE"
meshtastic --port "$PORT" --info > "$BACKUP_FILE"
echo " Backup Saved: $BACKUP_FILE"

# ---------------------------------------------------------
# STEP 3: Terminal Lockdown
# ---------------------------------------------------------

echo -e "\n[*] Severing physical interfaces and engaging Remote PKC Management..."

echo -e "\n[39/40] Writing security.serial_enabled configuration..."
meshtastic --port "$PORT" --set security.serial_enabled "$PRODUCTION_SERIAL_ENABLED"
wait_for_port "$PORT"

echo -e "\n[40/40] Writing security.is_managed configuration..."
meshtastic --port "$PORT" --set security.is_managed true
wait_for_port "$PORT"

echo -e "\n============================================="
echo " SUCCESS: Node is hardened and locked."

if [ "$PRODUCTION_SERIAL_ENABLED" = "false" ]; then
  echo " 🔒 WARNING: Physical USB configuration port is now INACTIVE."
  echo " Any adjustments must be run Over-The-Air (OTA) via the Admin Node."
fi
echo "=============================================\n"
