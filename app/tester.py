import requests
import time

url = "http://127.0.0.1:54627"
n_requests = 8000
times = []

for i in range(n_requests):
    start = time.time()
    response = requests.get(url)
    end = time.time()
    times.append(end - start)
    print(f"Request #{i+1} - Status: {response.status_code} - Time: {end - start:.4f}s")

print(f"\nPromedio de tiempo por request: {sum(times)/n_requests:.4f}s")
print(f"Tiempo total para {n_requests} requests: {sum(times):.4f}s")
