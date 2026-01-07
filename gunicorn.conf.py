import multiprocessing

# Server socket
bind = "0.0.0.0:8080"

# Worker processes
workers = multiprocessing.cpu_count() * 2 + 1

# Restart workers after this many requests, to help prevent memory leaks
max_requests = 1000
max_requests_jitter = 50

# Log
accesslog = "-"
errorlog = "-"