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
