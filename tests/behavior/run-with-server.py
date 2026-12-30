#!/usr/bin/env python3
"""Starts an HTTP server on a free local port, runs the given test with the server's base URL as its argument, and
exits with the test's status. The server only listens on 127.0.0.1."""
import gzip
import http.server
import os
import subprocess
import sys
import threading
import time


class Handler(http.server.BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def reply(self, status, body=b'', headers=()):
        self.send_response(status)
        for name, value in headers:
            self.send_header(name, value)
        self.send_header('Content-Length', str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == '/slow':
            time.sleep(5)
            self.reply(200, b'late')
        elif self.path == '/gzip':
            self.reply(200, gzip.compress(b'hello'), [('Content-Encoding', 'gzip')])
        elif self.path == '/set-cookie':
            self.reply(302, headers=[('Set-Cookie', 'behavior=1; Path=/'), ('Location', '/cookie')])
        elif self.path == '/cookie':
            self.reply(200, (self.headers.get('Cookie') or 'none').encode())
        elif self.path == '/repeated':
            self.reply(200, headers=[('X-Behavior', '1'), ('X-Behavior', '2')])
        else:
            self.reply(200, ('GET ' + self.path).encode())

    def do_POST(self):
        body = self.rfile.read(int(self.headers.get('Content-Length', 0)))
        if self.path == '/see-other':
            self.reply(303, headers=[('Location', '/target')])
        else:
            self.reply(200, b'POST ' + self.path.encode() + b' ' + body)


def main():
    server = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Handler)
    server.daemon_threads = True
    threading.Thread(target=server.serve_forever, daemon=True).start()

    # A proxy configured on the machine must not get in the way.
    environment = {name: value for name, value in os.environ.items()
                   if name.lower() not in ('http_proxy', 'https_proxy', 'all_proxy')}
    environment['no_proxy'] = '*'
    url = 'http://127.0.0.1:%d' % server.server_port
    status = subprocess.run(sys.argv[1:] + [url], env=environment).returncode
    # A negative status is the signal which ended the test.
    if status < 0:
        print('The test was ended by signal %d' % -status, flush=True)
        status = 1
    sys.exit(status)


if __name__ == '__main__':
    main()
