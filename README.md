<div align="center">

# Student Planner · Lịch Học Cá Nhân

**A private, offline-first study planner for macOS — class timetables, exams, tasks and reminders in one place.**

English · [Tiếng Việt](README.vi.md)

![macOS](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Tauri](https://img.shields.io/badge/Tauri-2-24C8DB?logo=tauri&logoColor=white)
![React](https://img.shields.io/badge/React-TypeScript-61DAFB?logo=react&logoColor=black)
![Python](https://img.shields.io/badge/Flask-Python%203.11-3776AB?logo=python&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![Tests](https://img.shields.io/badge/tests-2%2C000%2B-brightgreen)
![Offline](https://img.shields.io/badge/data-stays%20on%20your%20Mac-success)

</div>

---

## Overview

Student Planner is a single-user desktop app built for university students. It turns an official
timetable PDF or a screenshot of the student portal into a full semester of recurring classes, keeps
track of exams and assignments, and pushes reminders to **both the Mac and the iPhone** — even while
the laptop lid is closed.

Everything runs **locally**. There are no accounts, no telemetry and no cloud backend: the app only
talks to `127.0.0.1`, and the one deliberate exception is syncing reminders through the user's own
iCloud Calendar and Reminders.

The interface is in Vietnamese and is tailored to the timetable formats of Phenikaa University, but
the period-to-time table, shift times and import rules are configurable.

## Features

### 📅 Classes, semesters and exams
- Semesters with weekly recurring classes; one subject can have **several schedules** (different
  rooms, weekdays or date ranges, e.g. after the Lunar New Year break).
- Configurable **class shifts and period table** (e.g. periods 1–3 → 06:45–09:25).
- Move or cancel a single session without touching the rest of the series.
- Exam schedule with clash warnings and earlier, repeated reminders.

### 📥 Import instead of typing
- **Official timetable PDF** → a whole semester in seconds (reads the PDF text layer, no OCR).
- **Screenshots** of the weekly timetable or the exam table → recognised fully offline with
  EasyOCR, including weeks that span two months.
- Paste with **⌘V**, drag and drop, or pick a file. Every import shows an editable preview,
  flags uncertain cells and never creates duplicates.
- Personal data in the source (name, student ID, candidate number) is discarded at read time;
  uploaded images and PDFs are processed in memory and never stored.

### ✅ Tasks
- Smart lists (Today, Tomorrow, Next 7 days, All), custom lists, tags with colours, priorities,
  ★ Important, and a 30-day Trash.
- **Natural-language quick add in Vietnamese** — e.g. `Nộp bài QTDA thứ 6 9h #Gấp *` becomes a task
  due Friday 09:00, tagged *Gấp*, marked important. Dates, times, ranges, lists, tags, priority and
  recurrence are all understood.
- **Recurring tasks** (daily, every N days, weekly on chosen days, monthly) with
  "this occurrence / this and following" editing.
- **Kanban board** (To do · In progress · Done) with drag and drop and full keyboard support.
- Automatic deadlines for e-learning and evening classes (configurable rule).

### 🗓 Calendar
- Day / week / month views; drag to reschedule, resize to change duration, drag on empty space to
  create a task.

### 📎 Attachments & search
- Attach PDFs, images and Office files to tasks, subjects, sessions and exams; preview PDFs and
  images in-app. Content-addressed storage (SHA-256) keeps one copy of duplicates.
- **⌘F search** across tasks, subjects, sessions, exams, tags and file names — accent-insensitive.

### 🔔 Reminders on Mac and iPhone
- A small background agent writes classes, tasks and exams into Apple **Calendar** and
  **Reminders**; iCloud delivers them to the iPhone, so alerts fire even when the Mac is asleep.
- Optional daily digest at 05:00 and multi-step alerts for important items.

### 💾 Backup & restore
- Automatic daily backup (database + attachments) to iCloud Drive or an external drive, rotation of
  the last 14 copies, catch-up after sleep, and one-click restore with a safety snapshot.

## Architecture

```mermaid
flowchart LR
    subgraph Mac["macOS"]
        App["Desktop app<br/>Tauri 2"]
        Agent["LichHocAgent<br/>Python + EventKit"]
        Cal["Calendar &<br/>Reminders"]
        subgraph Docker["Docker (OrbStack)"]
            Web["Web UI<br/>React + nginx"]
            API["Backend API<br/>Flask"]
            OCR["OCR & PDF<br/>EasyOCR · pdfplumber"]
            DB[("PostgreSQL 16")]
            Files[("Attachments<br/>volume")]
        end
    end
    iCloud(("iCloud"))
    Phone["iPhone"]

    App -->|127.0.0.1:8080| Web
    Web --> API
    API --> OCR
    API --> DB
    API --> Files
    Agent -->|sync feed| API
    Agent --> Cal
    Cal --> iCloud --> Phone
    Agent -.->|daily backup| iCloud
```

| Component | Stack | Runs |
|-----------|-------|------|
| Backend & database | Flask, SQLAlchemy, Alembic, PostgreSQL 16 | Docker |
| Import engine | EasyOCR (CPU), pdfplumber, custom Vietnamese date/time parser | Docker |
| Web UI | React, TypeScript, Vite, Tailwind CSS, FullCalendar, dnd-kit | Docker (nginx) |
| Desktop app | Tauri 2 (Rust) | `/Applications` |
| Reminder & backup agent | Python 3.11, PyObjC / EventKit, LaunchAgent | Background on macOS |

## Getting started

**Requirements:** macOS 14+, [OrbStack](https://orbstack.dev) or Docker Desktop. To build the
desktop app and the agent you also need Rust (`rustup`), Xcode Command Line Tools and Python 3.11.
Internet access is only needed for the first build.

```bash
git clone https://github.com/kanrezza/Student_planner.git
cd Student_planner

docker compose up -d --build        # backend, database and web UI
open http://127.0.0.1:8080          # use it in the browser…

desktop/scripts/install.sh          # …or install the macOS app into /Applications
mac-agent/scripts/install.sh        # reminders on Mac & iPhone + automatic backups
```

Then open **Cài đặt → Nhắc lịch và đồng bộ** (Settings → Reminders & sync) in the app, turn sync on and allow Calendar and Reminders
access when macOS asks.

> ⚠️ `docker compose down -v` deletes all data volumes. Use `docker compose down` to stop the app.

A detailed user guide (Vietnamese) — every feature, keyboard shortcuts, where data lives, backup and
troubleshooting — is in **[docs/huong-dan.md](docs/huong-dan.md)**.

## Privacy

- No accounts, analytics or update checks; the app listens on `127.0.0.1` only.
- Imported images and PDFs are processed in memory and discarded; names and student IDs are
  dropped while parsing.
- Data lives in Docker volumes on the Mac's internal disk, independent of the project folder.
- The only outbound path is the user's own iCloud (Calendar, Reminders, iCloud Drive backups).
- Real sample files are excluded from Git; tests use synthetic timetables and fictional names.

## How it was built: Spec-Driven Development

Every feature followed the [Spec Kit](https://github.com/github/spec-kit) workflow —
**constitution → specify → clarify → plan → tasks → analyze → implement** — and its artefacts
(spec, research, data model, API contracts, task list, validation report) are versioned in
[`specs/`](specs/):

| # | Feature | Highlights |
|---|---------|-----------|
| 001 | [Task & class scheduler](specs/001-task-class-scheduler/) | Semesters, recurring classes, exams, OCR import, Calendar/Reminders sync |
| 002 | [Redesign & macOS app](specs/002-redesign-macos-app/) | Three-pane UI, week calendar with drag & drop, Tauri desktop app |
| 003 | [Backup, quick add, recurrence, search](specs/003-backup-nl-recurring-search/) | Automatic backups, Vietnamese natural-language parser, recurring tasks, ⌘F |
| 004 | [PDF semester import](specs/004-pdf-semester-import/) | Official timetable PDF → full semester, period table |
| 005 | [Kanban & attachments](specs/005-kanban-attachments/) | Kanban board, content-addressed file attachments |
| 006 | [Footprint reduction](specs/006-giam-dung-luong/) | ~5.7 GB smaller, isolated test stack |

## Testing

```bash
make test        # lint + backend, frontend, agent, Tauri and persistence tests
make test-ocr    # also runs real OCR on sample images (~5 min)
```

More than 2,000 automated tests cover the backend (pytest), frontend (Vitest), agent and Rust shell.
All tests that write data run on a separate Compose project (`lichhoc-test`, port 18080) with its own
volumes, and are refused if the configuration ever points at the real data.

## Project structure

```
backend/      Flask API, OCR & PDF import, migrations, tests
frontend/     React + TypeScript web UI
desktop/      Tauri 2 macOS shell
mac-agent/    Calendar/Reminders sync and backup agent
scripts/      test, backup, restore and validation scripts
specs/        Spec-Driven Development artefacts for each feature
docs/         User guide
```

## Roadmap

- Replace EasyOCR with Apple Vision to drop PyTorch from the image and improve Vietnamese accuracy.
- Optional self-contained mode (SQLite, no Docker) for a one-click install.
- Per-subject notes and checklists inside tasks.
- Grade tracking and GPA per semester.
