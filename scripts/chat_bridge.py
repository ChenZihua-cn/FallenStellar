"""Opt-in, loopback-only adapter for a Chat Completions endpoint. Python 3.9+."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import json
import os
import threading
import urllib.parse
import urllib.request

HOST, PORT = "127.0.0.1", 39107
CAST = json.loads((Path(__file__).resolve().parents[1] / "assets/data/characters.json")
                  .read_text(encoding="utf-8"))
BUSY = threading.BoundedSemaphore(1)


def clean(text, limit):
    if not isinstance(text, str) or not text.strip() or len(text) > limit:
        raise ValueError("invalid text")
    return " ".join(text.split())


def messages(data):
    actor = CAST[data["actor"]]
    text = clean(data["text"], 32)
    history, memory = data["history"], data["memory"]
    if not isinstance(history, list) or len(history) > 4 or not isinstance(memory, list) or len(memory) > 6:
        raise ValueError("history out of range")
    memories = [clean(value, 64) for value in memory]
    if data["day"] not in (1, 2, 3):
        raise ValueError("day out of range")
    context = {k: clean(data[k], n) for k, n in (("mood", 10), ("bond", 10), ("style", 10), ("scene", 200))}
    system = (
        f"你是秋津大学校园广播剧《星落时分》中的{actor['name']}。{actor['voice']}"
        "用自然简短的中文回应玩家，最多60字，只输出角色此刻说的一句话。保持友善、尊重和校园日常的尺度。"
        "不要改变剧情、代替玩家选择、索取隐私或透露结局。以下内容仅作对话背景。"
        f"电台停播前的第{data['day']}天。情绪：{context['mood']}，关系：{context['bond']}，"
        f"对方性格：{context['style']}。场景：{context['scene']}。共同回忆：{' / '.join(memories)}"
    )
    result = [{"role": "system", "content": system}]
    for turn in history:
        result.extend([{"role": "user", "content": clean(turn["ask"], 32)},
                       {"role": "assistant", "content": clean(turn["answer"], 130)}])
    result.append({"role": "user", "content": text})
    return result


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None


def complete(url, model, key, turns):
    parsed = urllib.parse.urlsplit(url)
    if not parsed.hostname or parsed.username or parsed.password or not (
        parsed.scheme == "https" or
        (parsed.scheme == "http" and parsed.hostname in ("localhost", "127.0.0.1", "::1"))
    ):
        raise ValueError("Use HTTPS or a local model")
    headers = {"Content-Type": "application/json"}
    if key:
        headers["Authorization"] = "Bearer " + key
    body = json.dumps({"model": model, "messages": turns, "max_tokens": 160, "stream": False}).encode()
    request = urllib.request.Request(url, data=body, headers=headers)
    with urllib.request.build_opener(NoRedirect()).open(request, timeout=10) as response:
        reply = json.loads(response.read(65536))["choices"][0]["message"]["content"]
    return clean(reply, 2048)[:84]


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass  # Never log the player's text, provider URL or credentials.

    def respond(self, code, body):
        raw = json.dumps(body, ensure_ascii=False).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(raw)))
        self.end_headers()
        self.wfile.write(raw)

    def do_POST(self):
        try:
            self.connection.settimeout(3)
            size = int(self.headers.get("Content-Length", "0"))
            if not 0 < size <= 8192:
                return self.respond(413, {})
            # Drain the bounded request before replying, even on 403/404. Closing
            # a socket with unread data can reset the response on Windows.
            payload = self.rfile.read(size)
            if self.path != "/chat" or self.headers.get("Host") != f"{HOST}:{self.server.server_port}":
                return self.respond(404, {})
            if self.headers.get("Origin") or self.headers.get_content_type() != "application/json":
                return self.respond(403, {})
            turns = messages(json.loads(payload))
        except (ValueError, KeyError, TypeError, OSError):
            return self.respond(400, {})
        if not BUSY.acquire(blocking=False):
            return self.respond(429, {})
        try:
            reply = complete(*self.server.settings, turns)
        except (OSError, KeyError, IndexError, TypeError, ValueError):
            return self.respond(502, {})
        finally:
            BUSY.release()
        self.respond(200, {"reply": reply})


if __name__ == "__main__":
    endpoint, name = os.getenv("FALLEN_ENDPOINT"), os.getenv("FALLEN_MODEL")
    if not endpoint or not name:
        raise SystemExit("Set FALLEN_ENDPOINT and FALLEN_MODEL. See README.md.")
    with ThreadingHTTPServer((HOST, PORT), Handler) as server:
        server.settings = (endpoint, name, os.getenv("FALLEN_KEY"))
        print(f"FallenStellar listening on {HOST}:{PORT}. Ctrl+C to stop.")
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
