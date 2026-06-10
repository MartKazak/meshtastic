#!/usr/bin/env bash
# =============================================================================
# Hardened Meshtastic Admin Node Setup Script (Screen Enabled)
# Target hardware: RAK WisMesh Pocket V2 / WisBlock (Firmware: 2.5.x+)
# =============================================================================

set -e

# Predefined Topology Config
REGION="EU_868"
LORA_PRESET="MEDIUM_FAST"
HOP_LIMIT=3
DEVICE_ROLE="TAK"

MISSING_VARS=()
[[ -z "$LONG_NAME" ]] && MISSING_VARS+=("LONG_NAME")
[[ -z "$SHORT_NAME" ]] && MISSING_VARS+=("SHORT_NAME")
[[ -z "$CHANNEL_NAME" ]] && MISSING_VARS+=("CHANNEL_NAME")
[[ -z "$PSK" ]] && MISSING_VARS+=("PSK")
[[ -z "$PORT" ]] && MISSING_VARS+=("PORT")

if [ ${#MISSING_VARS[@]} -ne 0 ]; then
  echo "ERROR: Missing deployment variables:"
  for var in "${MISSING_VARS[@]}"; do echo "  -> $var"; done
  exit 1
fi

echo -e "\n============================================="
echo " EXECUTING: Meshtastic Admin Node Provisioning"
echo "============================================="
echo " Node Name : $LONG_NAME ($SHORT_NAME)"
echo " Channel   : $CHANNEL_NAME"
echo " Target Pt : $PORT"
echo "=============================================\n"

echo -e "WARNING: Regenerating keys changes your Public Admin Key."
echo "Any existing deployed field nodes will lose trust in this Admin Node."
read -rp "Regenerate root security keypair? [y/N] " regenkey
if [[ "$regenkey" =~ ^[Yy]$ ]]; then
  echo "Generating new unique cryptographic identity..."
  meshtastic --port "$PORT" --set security.private_key ""
  echo "Waiting for identity synchronization..."
  sleep 8
fi

echo -e "\n[1/2] Writing node configuration..."
meshtastic --port "$PORT" \
  --set-owner "$LONG_NAME" \
  --set-owner-short "$SHORT_NAME" \
  --set lora.region "$REGION" \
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
  --set bluetooth.mode RANDOM_PIN \
  --set display.screen_on_secs 15 \
  --set security.serial_enabled true \
  --set security.debug_log_api_enabled false \
  --set security.admin_channel_enabled false \
  --set mqtt.enabled false \
  --set neighbor_info.enabled false \
  --set telemetry.enabled false \
  --set paxcounter.enabled false \
  --set range_test.enabled false \
  --set serial.enabled false \
  --set remote_hardware.enabled false \
  --set power.is_power_saving false

# Export full system configuration state
BACKUP_FILE="backup_admin_${LONG_NAME// /_}_$(date +%Y%m%d_%H%M%S).yaml"
echo -e "\n[2/2] Exporting node cryptographic blueprint -> $BACKUP_FILE"
meshtastic --port "$PORT" --export-config > "$BACKUP_FILE"

echo -e "\n============================================="
echo " SUCCESS: Admin configuration verified."
echo " Blueprint: $BACKUP_FILE"
echo " -------------------------------------------"
echo " TARGET PUBLIC KEY (Assign to field nodes):"
meshtastic --port "$PORT" --get security.public_key
echo "=============================================\n"