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
