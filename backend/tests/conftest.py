"""Khung test: database test riêng (`lichhoc_test`), chạy migration một lần mỗi phiên test,
mỗi test chạy trong transaction rồi rollback (dữ liệu mặc định từ migration luôn còn nguyên)."""

import os
from datetime import datetime

import pytest
from flask_migrate import upgrade
from sqlalchemy import text
from sqlalchemy.orm import scoped_session, sessionmaker

from app import create_app
from app.config import TEST_DATABASE_URL
from app.extensions import db
from app.lib import timeutil

if "TEST_DATABASE_URL" not in os.environ:
    pytest.exit(
        "Từ chối chạy pytest: chưa có TEST_DATABASE_URL. Test ghi/xoá database nên chỉ được chạy trong "
        "stack test riêng (docker-compose.test.yml): dùng `make test` hoặc ./scripts/test.sh, "
        "không chạy `docker compose run backend pytest` trên app thật.",
        returncode=2,
    )

# "Hôm nay" cố định cho các test có dữ liệu mẫu gắn với học kỳ 2026–2027 (Thứ Ba 10/11/2026, 10:00).
FROZEN_NOW = datetime(2026, 11, 10, 10, 0, tzinfo=timeutil.TZ)


@pytest.fixture(scope="session")
def app(tmp_path_factory):
    # Không bao giờ để test chạm volume thật `lichhoc_attachments` (file đính kèm của người dùng).
    app = create_app(
        {
            "SQLALCHEMY_DATABASE_URI": TEST_DATABASE_URL,
            "TESTING": True,
            "ATTACHMENTS_DIR": str(tmp_path_factory.mktemp("kho-session")),
        }
    )
    with app.app_context():
        # Bắt đầu từ schema trống rồi chạy đúng các migration như môi trường thật.
        db.session.execute(text("DROP SCHEMA IF EXISTS public CASCADE"))
        db.session.execute(text("CREATE SCHEMA public"))
        db.session.commit()
        upgrade()
        db.session.remove()
    yield app


@pytest.fixture
def frozen_now(monkeypatch):
    """Cố định `timeutil.now()`/`today()` ở FROZEN_NOW để test không phụ thuộc ngày thật.

    Chỉ dùng cho test cần nó, không autouse toàn cục: sao lưu so `created_at` do database đặt
    (giờ thật) với `timeutil.now()`, nên đóng băng đồng hồ ứng dụng sẽ làm lệch các test đó.
    """
    monkeypatch.setattr(timeutil, "now", lambda: FROZEN_NOW)
    return FROZEN_NOW


@pytest.fixture
def db_session(app):
    """Session gắn với một transaction ngoài; `commit()` trong code chỉ giải phóng savepoint."""
    with app.app_context():
        connection = db.engine.connect()
        transaction = connection.begin()
        # Session thuần của SQLAlchemy gắn chặt vào `connection` (session của Flask-SQLAlchemy
        # tự chọn engine riêng và bỏ qua `bind`, làm dữ liệu test bị ghi thật).
        session = scoped_session(
            sessionmaker(bind=connection, join_transaction_mode="create_savepoint")
        )
        original_session = db.session
        db.session = session
        try:
            yield session
        finally:
            session.remove()
            transaction.rollback()
            connection.close()
            db.session = original_session


@pytest.fixture
def client(app, db_session):
    return app.test_client()


@pytest.fixture(scope="module")
def isolated_app(tmp_path_factory):
    """App chạy trên database riêng `lichhoc_restore_test`, KHÔNG bọc trong transaction của test.

    `pg_restore` cần khoá độc quyền nên không chạy được khi test đang giữ transaction mở
    (feature 003, khôi phục). Mỗi module test có một database mới, xoá khi xong.
    """
    import sqlalchemy as sa
    from sqlalchemy.engine import make_url

    name = "lichhoc_restore_test"
    base = make_url(TEST_DATABASE_URL)
    admin = sa.create_engine(base.set(database="postgres"), isolation_level="AUTOCOMMIT")
    with admin.connect() as conn:
        conn.execute(sa.text(f"DROP DATABASE IF EXISTS {name} WITH (FORCE)"))
        conn.execute(sa.text(f"CREATE DATABASE {name}"))
    flag = tmp_path_factory.mktemp("bao-tri") / "restoring"
    app = create_app(
        {
            "SQLALCHEMY_DATABASE_URI": base.set(database=name).render_as_string(
                hide_password=False
            ),
            "TESTING": True,
            "RESTORE_FLAG_PATH": str(flag),
            "ATTACHMENTS_DIR": str(tmp_path_factory.mktemp("kho-khoi-phuc")),
        }
    )
    with app.app_context():
        upgrade()
        db.session.remove()
    yield app
    with app.app_context():
        db.session.remove()
        db.engine.dispose()
    with admin.connect() as conn:
        conn.execute(sa.text(f"DROP DATABASE IF EXISTS {name} WITH (FORCE)"))
    admin.dispose()


@pytest.fixture(autouse=True)
def attachments_dir(app, tmp_path):
    """Mỗi test dùng thư mục file đính kèm riêng (không đụng volume thật `lichhoc_attachments`)."""
    previous = app.config.get("ATTACHMENTS_DIR")
    app.config["ATTACHMENTS_DIR"] = str(tmp_path / "attachments")
    yield tmp_path / "attachments"
    app.config["ATTACHMENTS_DIR"] = previous
