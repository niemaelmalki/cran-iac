import os
import time
import urllib.request

DU_HOST = os.environ.get("DU_HOST", "cran-du")
RU_ID = os.environ.get("RU_ID", "RU1")

print(f"[{RU_ID}] démarrage, cible : {DU_HOST}", flush=True)

n = 0
while True:
    n += 1
    try:
        req = urllib.request.Request(
            f"http://{DU_HOST}:8080",
            data=f"{RU_ID} message {n}".encode(),
            method="POST",
        )
        urllib.request.urlopen(req, timeout=3)
        print(f"[{RU_ID}] envoyé #{n}", flush=True)
    except Exception as e:
        print(f"[{RU_ID}] erreur : {e}", flush=True)
    time.sleep(2)
