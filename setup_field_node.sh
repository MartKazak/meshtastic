#!/usr/bin/env bash
# =============================================================================
# Hardened Meshtastic Field Node Setup Script (Screen Enabled Lockdown)
# Target hardware: RAK WisBlock 4630 / Pocket V2 (Firmware: 2.5.x+)
# =============================================================================

set -e

# Predefined Topology Config
REGION="EU_868"
LORA_PRESET="MEDIUM_FAST"
HOP_LIMIT=3
DEVICE_ROLE="TAK"
PRODUCTION_SERIAL_ENABLED=true

# Ensure all variables are supplied via environment
MISSING_VARS=()
[[ -z "$LONG_NAME" ]] && MISSING_VARS+=("LONG_NAME")
[[ -z "$SHORT_NAME" ]] && MISSING_VARS+=("SHORT_NAME")
[[ -z "$CHANNEL_NAME" ]] && MISSING_VARS+=("CHANNEL_NAME")
[[ -z "$PSK" ]] && MISSING_VARS+=("PSK")
[[ -z "$ADMIN_KEY" ]] && MISSING_VARS+=("ADMIN_KEY")
[[ -z "$PORT" ]] && MISSING_VARS+=("PORT")

if [ ${#MISSING_VARS[@]} -ne 0 ]; then
  echo "ERROR: Missing deployment variables:"
  for var in "${MISSING_VARS[@]}"; do echo "  -> $var"; done
  exit 1
fi

wait_for_port() {
  local port="$1"
  echo "⏳ Waiting for serial port ($port) to reconnect and stabilize..."

  # Allow 3 seconds for the host operating system to register the hardware drop
  sleep 3

  for i in {1..30}; do
    if [ -e "$port" ] || [ -c "$port" ]; then
      # Port detected! Allow 2 seconds for the USB stack to bind completely
      sleep 2
      echo "✅ Port $port is online and ready."
      return 0
    fi
    sleep 1
  done

  echo "❌ ERROR: Timed out waiting for port $port to reappear."
  exit 1
}

echo -e "\n============================================="
echo " EXECUTING: Meshtastic Field Node Provisioning"
echo "============================================="
echo " Node Name : $LONG_NAME ($SHORT_NAME)"
echo " Trusted Key: base64:$ADMIN_KEY"
echo " Target Pt : $PORT"
echo "=============================================\n"

echo -e "\n[1/3] Resetting remote admin slots and writing node configuration..."
meshtastic --port "$PORT" \
  --set-owner "$LONG_NAME" \
  --set-owner-short "$SHORT_NAME" \
  --set lora.region "$REGION" || true \
  --set lora.modem_preset "$LORA_PRESET" \
  --set lora.hop_limit "$HOP_LIMIT" \
  --set lora.ignore_mqtt true \
  --set lora.config_ok_to_mqtt false \
  --ch-set name "$CHANNEL_NAME" --ch-index 0 \
  --ch-set psk "base64:$PSK" --ch-index 0 \
  --ch-set uplink_enabled false --ch-index 0 \
  --ch-set downlink_enabled false --ch-index 0 \
  --ch-set module_settings.position_precision 32 --ch-index 0 \
  --set device.role "$DEVICE_ROLE" \
  --set device.rebroadcast_mode LOCAL_ONLY \
  --set device.led_heartbeat_disabled true \
  --set device.node_info_broadcast_secs 3600 \
  --set position.gps_mode ENABLED \
  --set position.gps_update_interval 30 \
  --set position.position_broadcast_smart_enabled true \
  --set position.position_broadcast_secs 120 \
  --set bluetooth.enabled true \
  --set bluetooth.mode FIXED_PIN \
  --set bluetooth.fixed_pin 112233 \
  --set display.screen_on_secs 15 \
  --set security.debug_log_api_enabled false \
  --set security.admin_channel_enabled false \
  --set security.admin_key 0 \
  --set security.admin_key "base64:$ADMIN_KEY" \
  --set mqtt.enabled false \
  --set neighbor_info.enabled false \
  --set telemetry.enabled false \
  --set paxcounter.enabled false \
  --set range_test.enabled false \
  --set serial.enabled false \
  --set remote_hardware.enabled false \
  --set power.is_power_saving false

wait_for_port "$PORT"

# Export configuration state before terminal lockdown closes interface
BACKUP_FILE="backup_field_${LONG_NAME// /_}_$(date +%Y%m%d_%H%M%S).yaml"
echo -e "\n[2/3] Preserving deployment backup file -> $BACKUP_FILE"
meshtastic --port "$PORT" --export-config > "$BACKUP_FILE"

# Enforce Terminal Cryptographic Lockdown
echo -e "\n[3/3] Severing physical interfaces and engaging Remote PKC Management..."
meshtastic --port "$PORT" \
  --set security.serial_enabled "$PRODUCTION_SERIAL_ENABLED" \
  --set security.is_managed true

echo -e "\n============================================="
echo " SUCCESS: Node is hardened and locked."
echo " Backup Saved: $BACKUP_FILE"
if [ "$PRODUCTION_SERIAL_ENABLED" = "false" ]; then
  echo " 🔒 WARNING: Physical USB configuration port is now INACTIVE."
  echo " Any adjustments must be run Over-The-Air (OTA) via the Admin Node."
fi
echo "=============================================\n"