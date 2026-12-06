#!/usr/bin/env bash
# Chạy các kịch bản quickstart tự động được (V*, D*) trên database tạm trong stack test riêng, OCR thật (mất ~3 phút).
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$PWD"

# Mọi kịch bản ghi dữ liệu thử chạy trên stack test riêng (project lichhoc-test), không đụng dữ liệu thật.
use_test_stack() {
    source "$ROOT/scripts/lib-test-stack.sh"
    test_stack_env
    test_stack_guard
    trap test_stack_down EXIT
}

# ./scripts/validate.sh search-perf  — quickstart S5: 1.000 task + một học kỳ đầy đủ, mỗi truy vấn < 0,3 giây.
# (Chạy trên stack test riêng, không đụng dữ liệu thật.)
if [[ "${1:-}" == "search-perf" ]]; then
    use_test_stack
    docker compose up -d --wait db >/dev/null
    docker compose run --rm --quiet-pull -v "$PWD/backend:/app" backend \
        pytest tests/integration/test_search_perf.py -q -m slow
    exit $?
fi

# ./scripts/validate.sh backup-stale  — quickstart B5: giả lập "đã 4 ngày chưa sao lưu được".
# Dừng agent, lùi mốc sao lưu thành công gần nhất 4 ngày trong state.json, xoá dấu "đã báo", chạy lại.
# Hãy tháo ổ sao lưu (hoặc chọn thư mục không tồn tại) TRƯỚC, nếu không agent sẽ sao lưu bù ngay.
if [[ "${1:-}" == "backup-stale" ]]; then
    LABEL="vn.lichhoc.agent"
    DOMAIN="gui/$(id -u)"
    STATE="$HOME/Library/Application Support/LichHocAgent/state.json"
    launchctl bootout "$DOMAIN/$LABEL" 2>/dev/null || true
    python3 - "$STATE" <<'PY'
import json
import sys
from datetime import datetime, timedelta
from pathlib import Path

path = Path(sys.argv[1])
state = json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}
state["backup_last_success_at"] = (datetime.now() - timedelta(days=4)).isoformat()
state["backup_last_success_size"] = state.get("backup_last_success_size") or 1000
state["stale_notified_for"] = None
path.parent.mkdir(parents=True, exist_ok=True)
path.write_text(json.dumps(state, ensure_ascii=False, indent=2), encoding="utf-8")
print("Đã lùi mốc sao lưu thành công gần nhất 4 ngày.")
PY
    launchctl bootstrap "$DOMAIN" "$HOME/Library/LaunchAgents/$LABEL.plist"
    echo "Đã chạy lại agent: thông báo macOS sẽ hiện trong vòng 1 phút."
    exit 0
fi
DB=lichhoc_validate
use_test_stack
docker compose up -d --wait db >/dev/null
docker compose exec -T db psql -U lichhoc -q -c "DROP DATABASE IF EXISTS $DB" -c "CREATE DATABASE $DB" >/dev/null
docker compose run --rm --quiet-pull -v "$PWD/backend:/app" \
    -e DATABASE_URL="postgresql+psycopg://lichhoc:lichhoc@db:5432/$DB" -e PYTHONPATH=/app \
    backend sh -c "flask db upgrade >/dev/null 2>&1 && python /app/scripts_validate.py"
