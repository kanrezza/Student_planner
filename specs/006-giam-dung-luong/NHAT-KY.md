# 006 — Giảm dung lượng

Nhật ký từng mục. Không đụng volume `lichhoc_pgdata` / `lichhoc_attachments`.
Trước khi làm đã sao lưu `.lhbackup` thủ công (`LichHoc-2026-12-06-1859-thu-cong.lhbackup`).

Ban đầu: `lichhoc-backend:latest` 2.648 GB (2.648.474.125 B), `lichhoc-backend:spike` 2.457 GB,
`desktop/src-tauri/target` 2,6 GB, build cache Docker 2,11 GB (có thể thu hồi 1,19 GB).

## Mục 1 — Xoá image `lichhoc-backend:spike`
Image spike OCR cũ (04/11), không container nào dùng. `docker rmi lichhoc-backend:spike`.

## Mục 2 — Dọn bản debug của Tauri
`cargo clean --profile dev` trong `desktop/src-tauri`: xoá 4727 file, 1,6 GiB. Giữ `target/release` (1,0 GB, chứa bản bundle).
`target/` đã nằm trong `.gitignore`; lần sau chạy `tauri dev` sẽ tự build lại bản debug.

## Mục 3 — Bỏ `libgl1` khỏi Dockerfile backend
EasyOCR dùng `opencv-python-headless` nên không cần libGL. Giữ `libglib2.0-0`. Kiểm chứng bằng test OCR thật sau khi build.

## Mục 4 — Xoá `torch/test` và `torch/include` trong cùng lớp `pip install torch`
Giữ `torch/testing` (11 MB) vì `import torch` nạp module này; chỉ xoá `test` (116 MB) + `include` (63 MB).

## Mục 8 — Dọn build cache Docker
`docker builder prune -f`: thu hồi 1,194 GB (không tạo lại được thì build lần sau chậm hơn). Phần còn lại ~2,9 GB là cache đang gắn với image nên Docker giữ.

## Kết quả
| | Trước | Sau |
|---|---|---|
| `lichhoc-backend:latest` | 2.648 MB | 2.142 MB (−506 MB) |
| `lichhoc-backend:spike` | 2.457 MB | đã xoá |
| `desktop/src-tauri/target` | 2,6 GB | 1,0 GB |
| Build cache Docker (thu hồi được) | 1,19 GB | 0 |

Kiểm chứng: `make test-ocr` — lint, frontend 1365 test, agent 82 test, cargo 20 test, OCR thật 2 test, test lưu trữ đều qua.
Backend pytest: 671 qua, 2 lỗi do ngày cố định tháng 11/2026 trong test
(`test_move_to_another_day_sets_original_date_and_bumps_revision`, `test_khoi_phuc_giu_du_chuoi_task_lap_va_quy_tac`), không liên quan thay đổi này.
Số dòng 25 bảng trước/sau khớp; hai volume `lichhoc_pgdata` và `lichhoc_attachments` không bị đụng.

## Trước khi merge
**Test phụ thuộc ngày thật.** Thêm fixture `frozen_now` (`backend/tests/conftest.py`, cố định 10/11/2026 10:00) và áp dụng cho 4 test
(2 test lỗi ban đầu + `test_defaults_to_current_semester` sẽ hỏng từ 21/12/2026 + `test_nhan_e_learning_gan_cho_mon_va_tao_deadline`
sẽ hỏng khi hết các buổi tương lai). Không đóng băng toàn cục vì sao lưu so `created_at` (giờ database) với `timeutil.now()`.
Rà soát bằng plugin tạm ép đồng hồ ở 2026-02, 2026-11, 2026-12, 2027-01, 2027-08, 2028-03: backend, frontend (vitest) và agent không còn
test nào đổi kết quả theo ngày (nhóm `backup_*` chỉ lệch khi giả đồng hồ vì `created_at` do database đặt, ngoài đời thật hai đồng hồ trùng nhau).

**Test lưu trữ chạy trên stack riêng.** Trước đây `scripts/test-persistence.sh` chạy trên database chính và `docker compose kill backend db`
trên chính app đang dùng. Nay: `docker-compose.test.yml` (project `lichhoc-test`, volume `lichhoc-test_pgdata` / `lichhoc-test_attachments`,
cổng 18080, dùng lại image đã build); script có chốt chặn từ chối chạy nếu cấu hình giải ra trùng volume/project/cổng thật,
`persistence_check.py` từ chối chạy ngoài stack test, và stack test (kể cả volume) bị xoá khi kết thúc.
Lưu ý: `./scripts/test.sh` phần pytest vẫn tạo database `lichhoc_test` / `lichhoc_restore_test` bên trong volume `lichhoc_pgdata` (ngoài phạm vi mục này).

## Sau khi merge: test OCR, database test tách khỏi volume thật
- **Test OCR hiệu năng** (`backend/tests/ocr/test_ocr_fixtures.py`): đo **trung vị** thời gian các ảnh cùng loại (≤ 90 giây) và mỗi ảnh tối đa 150 giây,
  thay cho giới hạn cứng 90 giây/ảnh từng đỏ ngẫu nhiên (90,29 giây) khi máy bận.
- **pytest không còn tạo database trong `lichhoc_pgdata`**: `scripts/lib-test-stack.sh` (dùng chung) dựng stack `lichhoc-test`; `test.sh`, `test-persistence.sh`, `validate.sh`
  đều chạy trong đó. `TEST_DATABASE_URL` chuyển từ `docker-compose.yml` sang `docker-compose.test.yml`; `conftest.py` từ chối chạy khi thiếu biến này.
  Đã xoá `lichhoc_test` cũ (13 MB, 0 kết nối, bảng `tasks` rỗng) khỏi `lichhoc_pgdata` sau khi sao lưu `.lhbackup` (`lichhoc_restore_test` không còn tồn tại).
- Lưu ý: image `lichhoc-db:16` vẫn nướng sẵn `01-test-db.sql`, nên nếu volume thật bị tạo lại từ trống thì database rỗng `lichhoc_test` vẫn được tạo một lần lúc khởi tạo
  (pytest không bao giờ dùng nó). Bỏ hẳn cần build lại image và tạo lại container db thật, chưa làm.
- Lần `docker compose up -d` kế tiếp trên app thật sẽ tạo lại container backend (đã bỏ `TEST_DATABASE_URL` khỏi cấu hình); dữ liệu không đổi.
