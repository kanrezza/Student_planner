# Thư viện dùng chung (source, không chạy trực tiếp): stack compose RIÊNG cho mọi thứ ghi dữ liệu thử.
#
# Project `lichhoc-test` (docker-compose.test.yml): database, volume (`lichhoc-test_pgdata`,
# `lichhoc-test_attachments`) và cổng (mặc định 18080) riêng. pytest (database `lichhoc_test`,
# `lichhoc_restore_test`), test lưu trữ và validate.sh đều chạy ở đây, không bao giờ đụng app đang
# dùng hay `lichhoc_pgdata` / `lichhoc_attachments`.
#
# Cách dùng trong script (đã `cd` tới thư mục gốc dự án):
#   source "$ROOT/scripts/lib-test-stack.sh"
#   test_stack_env      # đặt biến môi trường để mọi `docker compose` sau đó nhắm vào stack test
#   test_stack_guard    # từ chối (thoát) nếu cấu hình giải ra vẫn trỏ vào dữ liệu thật
#   trap test_stack_down EXIT

TEST_STACK_GUARD_OK=false

test_stack_env() {
    export COMPOSE_PROJECT_NAME="lichhoc-test"
    export COMPOSE_FILE="docker-compose.yml:docker-compose.test.yml"
    export LICHHOC_TEST_PORT="${LICHHOC_TEST_PORT:-18080}"
    export LICHHOC_API="http://127.0.0.1:${LICHHOC_TEST_PORT}"
}

# Chốt chặn: cấu hình sau khi gộp phải là project lichhoc-test, volume `lichhoc-test_*`, không cổng 8080.
test_stack_guard() {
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
        TEST_STACK_GUARD_OK=true
    fi
    rm -f "$cfg"
    [[ "$TEST_STACK_GUARD_OK" == true ]]
}

# Gỡ stack test cùng volume của nó. Chỉ chạy sau khi test_stack_guard đã xác nhận stack tách biệt.
test_stack_down() {
    if [[ "$TEST_STACK_GUARD_OK" == true ]]; then
        docker compose down -v --remove-orphans >/dev/null 2>&1 || echo "⚠️  Chưa gỡ được stack test lichhoc-test"
    fi
}
