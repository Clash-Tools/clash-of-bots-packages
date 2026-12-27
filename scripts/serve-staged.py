"""Serves a repository that is not published yet, with the redirects GitHub uses.

/pages/... is GitHub Pages. /gh/latest/download/FILE and /gh/download/TAG/FILE are the GitHub releases.
Usage: serve-staged.py DIR    DIR holds pages/ and release/
"""

import http.server
import sys
from pathlib import Path

root = Path(sys.argv[1])


class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args):
        super().__init__(*args, directory=str(root))

    def do_GET(self):
        if self.path.startswith("/gh/"):
            self.send_response(302)
            self.send_header("Location", "/release/" + self.path.rsplit("/", 1)[-1])
            self.send_header("Content-Length", "0")
            self.end_headers()
        else:
            super().do_GET()


http.server.ThreadingHTTPServer(("", 8000), Handler).serve_forever()
