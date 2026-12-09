<div align="center">

# Lịch Học Cá Nhân · Student Planner

**Ứng dụng lập kế hoạch học tập cho macOS, chạy hoàn toàn trên máy: thời khoá biểu, lịch thi, công việc và nhắc lịch ở một nơi.**

[English](README.md) · Tiếng Việt

![macOS](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Tauri](https://img.shields.io/badge/Tauri-2-24C8DB?logo=tauri&logoColor=white)
![React](https://img.shields.io/badge/React-TypeScript-61DAFB?logo=react&logoColor=black)
![Python](https://img.shields.io/badge/Flask-Python%203.11-3776AB?logo=python&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![Tests](https://img.shields.io/badge/tests-2%2C000%2B-brightgreen)
![Offline](https://img.shields.io/badge/d%E1%BB%AF%20li%E1%BB%87u-n%E1%BA%B1m%20tr%C3%AAn%20m%C3%A1y-success)

</div>

---

## Giới thiệu

Lịch Học Cá Nhân là ứng dụng desktop cho một người dùng, làm riêng cho sinh viên đại học. App biến
file PDF thời khoá biểu chính thức hoặc ảnh chụp cổng sinh viên thành cả học kỳ buổi học lặp hằng
tuần, theo dõi lịch thi và bài tập, đồng thời nhắc lịch trên **cả Mac lẫn iPhone**, kể cả khi đã gập máy.

Mọi thứ chạy **trên máy**: không tài khoản, không thu thập dữ liệu, không máy chủ đám mây. App chỉ kết
nối `127.0.0.1`. Ngoại lệ duy nhất là đồng bộ nhắc lịch qua Lịch và Lời nhắc trong iCloud của chính
người dùng.

Giao diện tiếng Việt, được thiết kế theo định dạng thời khoá biểu của Đại học Phenikaa; bảng tiết,
giờ các ca và quy tắc nhập đều chỉnh được.

## Tính năng

### 📅 Môn học, học kỳ và lịch thi
- Học kỳ với các buổi học lặp hằng tuần; một môn có thể có **nhiều lịch** (đổi phòng, đổi thứ, đổi
  khoảng ngày, ví dụ sau kỳ nghỉ Tết).
- **Ca học và bảng tiết** chỉnh được (ví dụ tiết 1–3 → 06:45–09:25).
- Dời hoặc huỷ riêng một buổi mà không ảnh hưởng các buổi khác.
- Lịch thi có cảnh báo trùng giờ, nhắc sớm và nhắc nhiều lần.

### 📥 Nhập thay vì gõ tay
- **PDF thời khoá biểu chính thức** → cả học kỳ trong vài giây (đọc lớp chữ của PDF, không cần OCR).
- **Ảnh chụp** lịch tuần hoặc bảng lịch thi → nhận diện hoàn toàn offline bằng EasyOCR, xử lý được
  cả tuần nằm vắt qua hai tháng.
- Dán bằng **⌘V**, kéo thả hoặc chọn file. Luôn có bảng xem trước để sửa, đánh dấu ô chưa chắc chắn,
  không tạo trùng.
- Họ tên, mã sinh viên, số báo danh bị bỏ ngay khi đọc; ảnh và PDF chỉ xử lý trong bộ nhớ, không lưu lại.

### ✅ Công việc
- Danh sách thông minh (Hôm nay, Ngày mai, 7 ngày tới, Tất cả), danh sách riêng, nhãn màu, mức ưu
  tiên, ★ Quan trọng, Thùng rác giữ 30 ngày.
- **Thêm nhanh bằng câu tiếng Việt**: gõ `Nộp bài QTDA thứ 6 9h #Gấp *` là có task hạn 09:00 Thứ Sáu,
  nhãn *Gấp*, đánh dấu quan trọng. Hiểu được ngày, giờ, khoảng ngày, danh sách, nhãn, ưu tiên và cụm lặp.
- **Task lặp lại** (hằng ngày, mỗi N ngày, hằng tuần chọn nhiều thứ, hằng tháng), sửa theo
  "chỉ lần này / lần này và các lần sau".
- **Bảng Kanban** (Chưa làm · Đang làm · Xong), kéo thả và dùng đầy đủ bằng bàn phím.
- Tự tạo deadline cho môn E-Learning và buổi học tối (quy tắc chỉnh được).

### 🗓 Lịch
- Xem theo ngày / tuần / tháng; kéo để dời lịch, kéo dãn để đổi thời lượng, kéo vào ô trống để tạo task.

### 📎 File đính kèm và tìm kiếm
- Gắn PDF, ảnh, file Office vào task, môn học, buổi học và buổi thi; xem PDF và ảnh ngay trong app.
  Lưu theo mã băm SHA-256 nên file trùng chỉ giữ một bản.
- **Tìm kiếm ⌘F** trong task, môn học, buổi học, buổi thi, nhãn và tên file, không cần gõ dấu.

### 🔔 Nhắc lịch trên Mac và iPhone
- Một agent chạy nền ghi buổi học, task và buổi thi vào **Lịch** và **Lời nhắc** của Apple; iCloud
  đưa sang iPhone nên vẫn nhắc đúng giờ khi Mac đang ngủ.
- Bản tóm tắt hằng ngày lúc 05:00 và nhắc nhiều mốc cho mục quan trọng.

### 💾 Sao lưu và khôi phục
- Tự sao lưu hằng ngày (database và file đính kèm) vào iCloud Drive hoặc ổ rời, giữ 14 bản gần nhất,
  sao lưu bù khi máy ngủ, khôi phục một chạm kèm bản an toàn trước khi khôi phục.

## Kiến trúc

```mermaid
flowchart LR
    subgraph Mac["macOS"]
        App["App desktop<br/>Tauri 2"]
        Agent["LichHocAgent<br/>Python + EventKit"]
        Cal["Lịch &<br/>Lời nhắc"]
        subgraph Docker["Docker (OrbStack)"]
            Web["Giao diện web<br/>React + nginx"]
            API["Backend API<br/>Flask"]
            OCR["OCR & PDF<br/>EasyOCR · pdfplumber"]
            DB[("PostgreSQL 16")]
            Files[("Volume<br/>file đính kèm")]
        end
    end
    iCloud(("iCloud"))
    Phone["iPhone"]

    App -->|127.0.0.1:8080| Web
    Web --> API
    API --> OCR
    API --> DB
    API --> Files
    Agent -->|feed đồng bộ| API
    Agent --> Cal
    Cal --> iCloud --> Phone
    Agent -.->|sao lưu hằng ngày| iCloud
```

| Thành phần | Công nghệ | Chạy ở |
|------------|-----------|--------|
| Backend và CSDL | Flask, SQLAlchemy, Alembic, PostgreSQL 16 | Docker |
| Bộ nhập lịch | EasyOCR (CPU), pdfplumber, bộ hiểu ngày giờ tiếng Việt tự viết | Docker |
| Giao diện web | React, TypeScript, Vite, Tailwind CSS, FullCalendar, dnd-kit | Docker (nginx) |
| App desktop | Tauri 2 (Rust) | `/Applications` |
| Agent nhắc lịch và sao lưu | Python 3.11, PyObjC / EventKit, LaunchAgent | Chạy nền trên macOS |

## Cài đặt

**Yêu cầu:** macOS 14 trở lên, [OrbStack](https://orbstack.dev) hoặc Docker Desktop. Để build app
desktop và agent cần thêm Rust (`rustup`), Xcode Command Line Tools và Python 3.11. Chỉ cần Internet
ở lần build đầu.

```bash
git clone https://github.com/kanrezza/Student_planner.git
cd Student_planner

docker compose up -d --build        # backend, database và giao diện web
open http://127.0.0.1:8080          # dùng trên trình duyệt…

desktop/scripts/install.sh          # …hoặc cài app macOS vào /Applications
mac-agent/scripts/install.sh        # nhắc lịch trên Mac & iPhone + sao lưu tự động
```

Sau đó vào **Cài đặt → Nhắc lịch và đồng bộ**, bật đồng bộ và cho phép quyền Lịch, Lời nhắc khi macOS hỏi.

> ⚠️ `docker compose down -v` xoá toàn bộ dữ liệu. Dùng `docker compose down` để tắt app.

Hướng dẫn chi tiết từng tính năng, phím tắt, nơi lưu dữ liệu, sao lưu và xử lý sự cố:
**[docs/huong-dan.md](docs/huong-dan.md)**.

## Quyền riêng tư

- Không tài khoản, không thống kê, không tự kiểm tra cập nhật; app chỉ mở cổng trên `127.0.0.1`.
- Ảnh và PDF nhập vào chỉ xử lý trong bộ nhớ rồi bỏ đi; họ tên và mã sinh viên bị loại khi đọc.
- Dữ liệu nằm trong volume Docker trên ổ trong của Mac, không phụ thuộc thư mục dự án.
- Đường duy nhất ra ngoài là iCloud của chính người dùng (Lịch, Lời nhắc, sao lưu trên iCloud Drive).
- File mẫu thật bị chặn khỏi Git; test dùng thời khoá biểu giả lập và tên giả.

## Quy trình phát triển: Spec-Driven Development

Mọi tính năng đều làm theo quy trình [Spec Kit](https://github.com/github/spec-kit):
**constitution → specify → clarify → plan → tasks → analyze → implement**. Toàn bộ tài liệu (đặc tả,
nghiên cứu, mô hình dữ liệu, hợp đồng API, danh sách task, báo cáo kiểm chứng) được lưu trong
[`specs/`](specs/):

| # | Tính năng | Nội dung chính |
|---|-----------|----------------|
| 001 | [Quản lý công việc và lịch học](specs/001-task-class-scheduler/) | Học kỳ, buổi học lặp, lịch thi, nhập ảnh OCR, đồng bộ Lịch/Lời nhắc |
| 002 | [Giao diện mới và app macOS](specs/002-redesign-macos-app/) | Bố cục 3 cột, lịch tuần kéo thả, app desktop Tauri |
| 003 | [Sao lưu, thêm nhanh, lặp lại, tìm kiếm](specs/003-backup-nl-recurring-search/) | Sao lưu tự động, hiểu câu tiếng Việt, task lặp, ⌘F |
| 004 | [Nhập học kỳ từ PDF](specs/004-pdf-semester-import/) | PDF thời khoá biểu → cả học kỳ, bảng tiết |
| 005 | [Kanban và file đính kèm](specs/005-kanban-attachments/) | Bảng Kanban, lưu file theo mã băm nội dung |
| 006 | [Giảm dung lượng](specs/006-giam-dung-luong/) | Nhẹ hơn khoảng 5,7 GB, stack test tách riêng |

## Kiểm thử

```bash
make test        # lint + test backend, frontend, agent, Tauri và lưu trữ
make test-ocr    # thêm OCR thật trên ảnh mẫu (~5 phút)
```

Hơn 2.000 test tự động cho backend (pytest), frontend (Vitest), agent và phần Rust. Mọi test ghi dữ
liệu chạy trên project Compose riêng (`lichhoc-test`, cổng 18080) với volume riêng, và bị từ chối nếu
cấu hình trỏ nhầm vào dữ liệu thật.

## Cấu trúc thư mục

```
backend/      API Flask, nhập OCR & PDF, migration, test
frontend/     Giao diện web React + TypeScript
desktop/      App macOS Tauri 2
mac-agent/    Agent đồng bộ Lịch/Lời nhắc và sao lưu
scripts/      Script test, sao lưu, khôi phục, kiểm chứng
specs/        Tài liệu Spec-Driven Development của từng tính năng
docs/         Hướng dẫn sử dụng
```

## Lộ trình

- Thay EasyOCR bằng Apple Vision để bỏ PyTorch khỏi image và đọc dấu tiếng Việt tốt hơn.
- Chế độ độc lập (SQLite, không cần Docker) để cài bằng một bước.
- Ghi chú theo môn học và checklist trong task.
- Theo dõi điểm và GPA từng học kỳ.
