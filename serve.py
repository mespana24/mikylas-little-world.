# Run your site on your own computer:  python serve.py   then open http://localhost:8000
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
import functools, os

class Handler(SimpleHTTPRequestHandler):
    def send_head(self):
        if self.path.split('?')[0].rstrip('/') == '/admin':
            self.path = '/index.html'
        return super().send_head()

folder = os.path.dirname(os.path.abspath(__file__))
ThreadingHTTPServer(('127.0.0.1', 8000), functools.partial(Handler, directory=folder)).serve_forever()