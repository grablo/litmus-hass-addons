#!/bin/bash
# ============================================================================
# Litmus HA add-on entrypoint (mirrors litmus-docker/entrypoint.sh — keep in sync).
# HA add-ons get a persistent /data automatically; everything else lives in the
# container's writable layer and is LOST on add-on update/restart — so all of
# litmus's writable data is redirected onto /data below.
# ============================================================================
set -e

DATA_DIR="${LITMUS_DATA_DIR:-/data}"

# 1) Device identity persistence (stable pairing across recreation/updates)
if [ -s "${DATA_DIR}/machine-id" ]; then
    cp "${DATA_DIR}/machine-id" /etc/machine-id
elif [ ! -s /etc/machine-id ]; then
    cat /proc/sys/kernel/random/uuid | tr -d '-' > /etc/machine-id
    if [ -d "${DATA_DIR}" ] || mkdir -p "${DATA_DIR}" 2>/dev/null; then
        cp /etc/machine-id "${DATA_DIR}/machine-id" 2>/dev/null || true
    fi
fi
echo "[entrypoint] device identity ready"

# 1b) Persist litmus's writable data on /data — for HA add-ons ONLY /data survives
# updates/restarts. Redirect each data dir to a /data subdir via symlink, migrating
# any pre-existing content once. (The standalone Docker image persists these via
# named volumes; add-ons can't add volumes, so /data is the equivalent.)
persist_to_data() {
    real="$1"; store="${DATA_DIR}/$2"
    mkdir -p "$store"
    if [ -e "$real" ] && [ ! -L "$real" ]; then
        cp -an "$real/." "$store/" 2>/dev/null || true
        rm -rf "$real"
    fi
    mkdir -p "$(dirname "$real")"
    ln -sfn "$store" "$real"
}
persist_to_data /etc/litmus            config    # settings + secure/ + zigbee.conf
persist_to_data /var/litmus            var       # state, downloads, caches (recordings: see 1d)
persist_to_data /var/lib/.syscache-litmus     syscache  # security key/salt
persist_to_data /usr/lib/litmus/zigbee zigbee    # zigbee runtime + paired-device DB
echo "[entrypoint] persistent dirs linked to ${DATA_DIR} (config/var/syscache/zigbee)"

IMG=/opt/litmus-image/share

# 1c) /usr/share/litmus is the program's folder and stays in the image. Only its writable folders (AI models, registrations,
#     place media) live on /data/share, as links. Up to 2.11.0 the whole folder was a link to /data/share, so the program files
#     it copied there (local screen, sounds, catalogs, fonts…) are removed: they are the image's, never the user's.
SHARE=/usr/share/litmus
STORE="${DATA_DIR}/share"
MOVABLE="vision lpr tts stt media"
mkdir -p "$STORE"
for e in "$STORE"/* "$STORE"/.[!.]*; do
    { [ -e "$e" ] || [ -L "$e" ]; } || continue
    n=$(basename "$e")
    case " $MOVABLE " in *" $n "*) continue ;; esac
    [ -e "$IMG/$n" ] && rm -rf "$e"
done
for d in $MOVABLE; do
    mkdir -p "$STORE/$d"
    if [ ! -L "$SHARE/$d" ]; then
        rm -rf "$SHARE/$d"
        ln -s "$STORE/$d" "$SHARE/$d" || echo "[entrypoint] WARN: could not link $SHARE/$d to $STORE/$d"
    fi
    # Program files that ship inside those folders (vision/mbv2_035_feat.onnx, media/sample.*): from the image, on every start.
    if [ -d "$IMG/$d" ]; then
        cp -a "$IMG/$d/." "$STORE/$d/" || echo "[entrypoint] WARN: could not copy the bundled files of $d"
    fi
done

# 1d) Recordings, history and registrations of a new install go to Home Assistant's media folder (config.yaml `map: media:rw`),
#     as the Frigate add-on keeps its recordings in /media/frigate: they stay out of the add-on's backup and can be browsed in
#     Media. The controller still sees /var/litmus/data (a link), so its paths do not change.
#     An install that already has them on /data keeps them there: moving gigabytes on an update would hold the start for as
#     long as the copy takes and needs that much free space, for a change the user did not ask for.
REC=/media/litmus
OLD_REC="${DATA_DIR}/var/data"
if [ -L "$OLD_REC" ]; then
    :
elif [ -d "$OLD_REC" ] && [ -n "$(ls -A "$OLD_REC" 2>/dev/null)" ]; then
    echo "[entrypoint] recordings stay in ${OLD_REC} (kept from an earlier version)"
elif [ ! -d /media ]; then
    echo "[entrypoint] WARN: /media is not mapped — recordings stay in ${OLD_REC}"
else
    rmdir "$OLD_REC" 2>/dev/null || true
    mkdir -p "$REC"
    ln -s "$REC" "$OLD_REC" || echo "[entrypoint] WARN: could not link $OLD_REC to $REC"
fi

# 2) Library cache
ldconfig /usr/lib/litmus 2>/dev/null || true

# 3) Audio — Supervisor (audio: true) injects PulseAudio; PULSE_SERVER is provided.
[ -n "${PULSE_SERVER}" ] && echo "[entrypoint] PULSE_SERVER=${PULSE_SERVER}"

# 4) Remove stale single-instance lock (litmus records PID 1; /run persists across
#    restarts). Harmless once the controller uses flock; safe belt-and-suspenders.
rm -f /run/litmus.pid

# 5) Mirror litmus's file log to stdout so HA add-on logs show it.
if [ "${LITMUS_LOG_STDOUT:-1}" = "1" ]; then
    tail -n0 -F /var/log/litmus/log.txt 2>/dev/null &
fi

# 6) Run litmus as PID 1.
echo "[entrypoint] exec litmus ..."
exec /usr/bin/litmus/litmus
