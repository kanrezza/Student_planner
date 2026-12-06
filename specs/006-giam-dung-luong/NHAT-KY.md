# 006 — Giảm dung lượng

Nhật ký từng mục. Không đụng volume `lichhoc_pgdata` / `lichhoc_attachments`.
Trước khi làm đã sao lưu `.lhbackup` thủ công (`LichHoc-2026-12-06-1859-thu-cong.lhbackup`).

Ban đầu: `lichhoc-backend:latest` 2.648 GB (2.648.474.125 B), `lichhoc-backend:spike` 2.457 GB,
`desktop/src-tauri/target` 2,6 GB, build cache Docker 2,11 GB (có thể thu hồi 1,19 GB).

## Mục 1 — Xoá image `lichhoc-backend:spike`
Image spike OCR cũ (04/11), không container nào dùng. `docker rmi lichhoc-backend:spike`.
