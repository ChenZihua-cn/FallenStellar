"""No cloud account required. Exercise both HTTP hops on ephemeral loopback ports."""
from http.client import HTTPConnection
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import threading
import unittest

from scripts import chat_bridge as bridge


class Model(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        self.server.received.append((self.path, self.headers.get("Authorization"), body))
        self.send_response(200)
        self.end_headers()
        self.wfile.write(json.dumps({"choices": [{"message": {"content": "本地测试回信。"}}]}).encode())


class ChatTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.provider = ThreadingHTTPServer((bridge.HOST, 0), Model)
        cls.provider.received = []
        cls.service = ThreadingHTTPServer((bridge.HOST, 0), bridge.Handler)
        cls.service.settings = (f"http://127.0.0.1:{cls.provider.server_port}/v1/chat/completions", "fixture", "fake-key")
        for server in [cls.provider, cls.service]:
            threading.Thread(target=server.serve_forever, daemon=True).start()

    @classmethod
    def tearDownClass(cls):
        for server in [cls.service, cls.provider]:
            server.shutdown()
            server.server_close()

    def post(self, extra=None, **changes):
        payload = dict(actor="lin", text="一起录音吧", memory=["把窗关上"], mood="安心",
                       history=[dict(ask="你好", answer="嗯")], bond="相识", style="善于倾听",
                       scene="试音", day=2)
        payload.update(changes)
        conn = HTTPConnection(bridge.HOST, self.service.server_port, timeout=4)
        conn.request("POST", "/chat", json.dumps(payload), {"Content-Type":"application/json", **(extra or {})})
        response = conn.getresponse()
        value = json.loads(response.read())
        conn.close()
        return response.status, value

    def test_round_trip(self):
        self.assertEqual(self.post(), (200, {"reply":"本地测试回信。"}))
        path, auth, body = self.provider.received[-1]
        self.assertEqual(path, "/v1/chat/completions")
        self.assertEqual(auth, "Bearer fake-key")
        self.assertEqual(body["model"], "fixture")
        self.assertIn("林弦", body["messages"][0]["content"])
        self.assertIn("把窗关上", body["messages"][0]["content"])
        self.assertEqual([m["role"] for m in body["messages"]], ["system", "user", "assistant", "user"])

    def test_rejections_do_not_reach_model(self):
        before = len(self.provider.received)
        self.assertEqual(self.post(actor="other")[0], 400)
        self.assertEqual(self.post(text="　")[0], 400)
        self.assertEqual(self.post(text="a"*33)[0], 400)
        self.assertEqual(self.post({"Origin":"https://example.org"})[0], 403)
        self.assertEqual(self.post({"Host":"example.org"})[0], 404)
        self.assertEqual(self.post({"Content-Type":"text/plain"})[0], 403)
        self.assertEqual(len(self.provider.received), before)

    def test_no_plaintext_remote(self):
        with self.assertRaises(ValueError):
            bridge.complete("http://example.org/", "fixture", None, [])


if __name__ == "__main__":
    unittest.main()
