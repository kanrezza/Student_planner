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

source "$ROOT/scripts/lib-test-stack.sh"
test_stack_env

check() { python3 "$ROOT/scripts/persistence_check.py" "$@"; }  # hàm: đường dẫn có dấu cách
SNAPSHOT="$(mktemp -t lichhoc-persist.XXXXXX)"
cleanup() {
    test_stack_down
    rm -f "$SNAPSHOT"
}
trap cleanup EXIT

start_app() {
    docker compose up -d --wait >/dev/null 2>&1
}

test_stack_guard
echo "0. Dựng stack test riêng (project lichhoc-test, cổng ${LICHHOC_TEST_PORT}, volume lichhoc-test_*)"
test_stack_down  # bắt đầu từ trạng thái sạch (xoá stack test sót lại nếu lần trước bị ngắt)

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
