#!/usr/bin/env bash
# Test tự động: dữ liệu còn nguyên sau khởi động lại và sau khi tắt đột ngột
# (constitution Nguyên tắc V, FR-024, SC-008).
#
# Chạy trên MỘT STACK RIÊNG: project compose `lichhoc-test` (docker-compose.test.yml) với database,
# volume (`lichhoc-test_pgdata`, `lichhoc-test_attachments`) và cổng (mặc định 18080) riêng.
# Không bao giờ đụng app đang chạy, `lichhoc_pgdata` hay `lichhoc_attachments`; stack test (cả volume
# của nó) được xoá khi script kết thúc, kể cả khi lỗi.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

export COMPOSE_PROJECT_NAME="lichhoc-test"
export COMPOSE_FILE="docker-compose.yml:docker-compose.test.yml"
export LICHHOC_TEST_PORT="${LICHHOC_TEST_PORT:-18080}"
export LICHHOC_API="http://127.0.0.1:${LICHHOC_TEST_PORT}"

check() { python3 "$ROOT/scripts/persistence_check.py" "$@"; }  # hàm: đường dẫn có dấu cách
SNAPSHOT="$(mktemp -t lichhoc-persist.XXXXXX)"
GUARD_OK=false

# Chốt chặn: từ chối chạy nếu cấu hình sau khi gộp vẫn trỏ tới volume/project/cổng của app thật.
guard() {
    local cfg
    cfg="$(mktemp -t lichhoc-config.XXXXXX)"
    docker compose config --format json >"$cfg"
    if python3 - "$cfg" <<'PY'
import json
import sys

cfg = json.load(open(sys.argv[1]))
real = {"lichhoc_pgdata", "lichhoc_attachments"}
problems = []
if cfg.get("name") != "lichhoc-test":
    problems.append("project là " + repr(cfg.get("name")) + ", không phải lichhoc-test")
for key, vol in cfg.get("volumes", {}).items():
    name = str(vol.get("name", ""))
    if name in real or not name.startswith("lichhoc-test_"):
        problems.append("volume " + key + " -> " + repr(name))
for svc_name, svc in cfg.get("services", {}).items():
    for port in svc.get("ports", []):
        if int(port.get("published", 0)) == 8080:
            problems.append(svc_name + " giành cổng 8080 của app thật")
if problems:
    sys.exit("TỪ CHỐI CHẠY, cấu hình test không tách biệt khỏi dữ liệu thật: " + "; ".join(problems))
PY
    then
        GUARD_OK=true
    fi
    rm -f "$cfg"
    [[ "$GUARD_OK" == true ]]
}

teardown() {
    # Chỉ xoá stack test, và chỉ sau khi chốt chặn đã xác nhận nó tách biệt hoàn toàn.
    if [[ "$GUARD_OK" == true ]]; then
        docker compose down -v --remove-orphans >/dev/null 2>&1 || echo "⚠️  Chưa gỡ được stack test lichhoc-test"
    fi
}

cleanup() {
    teardown
    rm -f "$SNAPSHOT"
}
trap cleanup EXIT

start_app() {
    docker compose up -d --wait >/dev/null 2>&1
}

guard
echo "0. Dựng stack test riêng (project lichhoc-test, cổng ${LICHHOC_TEST_PORT}, volume lichhoc-test_*)"
teardown  # bắt đầu từ trạng thái sạch (xoá stack test sót lại nếu lần trước bị ngắt)

echo "1. Bật ứng dụng và tạo dữ liệu thử"
start_app
check cleanup  # dọn dữ liệu sót từ lần chạy lỗi trước (nếu có)
check setup "$SNAPSHOT"

echo "2. Tắt ứng dụng (docker compose down, giữ volume) rồi bật lại"
docker compose down >/dev/null 2>&1
start_app
check verify "$SNAPSHOT"

echo "3. Ghi thêm một task rồi tắt đột ngột (kill backend + database)"
check add-task "$SNAPSHOT"
docker compose kill backend db >/dev/null 2>&1
start_app
check verify "$SNAPSHOT"

echo "4. Tạo bản sao lưu, đọc lại khớp dữ liệu; nginx nhận file khôi phục lớn (không khôi phục lên dữ liệu thật)"
check backup-check

echo "✅ Dữ liệu còn nguyên sau khởi động lại và sau khi tắt đột ngột"
