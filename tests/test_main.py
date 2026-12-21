from app.main import app


def test_hello():
    client = app.test_client()
    resp = client.get("/")
    assert resp.status_code == 200
    assert "hello-api" in resp.get_json()["message"]


def test_health():
    client = app.test_client()
    assert client.get("/health").get_json() == {"status": "ok"}


def test_metrics():
    client = app.test_client()
    client.get("/")
    assert b"hello_requests_total" in client.get("/metrics").data
