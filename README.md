# Proyecto Flask App - Contenerizado

Este proyecto contiene una aplicación Flask simple, que puede correr localmente en un entorno virtual de Python o dentro de un contenedor Docker.

## Requisitos

- Python 3.12+
- pip
- Docker
- git
- Zsh/Bash

---

## 1️⃣ Entorno virtual (venv)

Crear y activar el entorno virtual:

```bash
# Crear el entorno virtual
python3 -m venv venv

# Activar el entorno virtual (MacOS/Linux)
source venv/bin/activate

# Instalar dependencias
pip install -r app/requirements.txt

# Desactivar el entorno virtual
deactivate
```
---

## 2️⃣ Ejecutar la app localmente con Python

```bash
# Activar el entorno virtual
source venv/bin/activate

# Ejecutar la app
python app/main.py
Luego, acceder en el navegador a:
http://localhost:5001
```

---
## 3️⃣ Docker
Contenido archivo Dockerfile
```yaml
FROM python:3.9-slim


#variables python
ENV PYTHONDONTWRITEBYTECODE 1
ENV PYTHONUNBUFFERED 1

# creamos directorio en donde se aloja la app dentro del contenedor
WORKDIR /app

COPY app/requirements.txt /app/

#instalamos las dependencias
RUN pip install --no-cache-dir -r /app/requirements.txt

# Copiar todo el código fuente de la aplicación al contenedor
COPY app/ /app/

# Exponer el puerto en el que la aplicación se ejecutará
EXPOSE 5001

# Comando para ejecutar la aplicación
CMD ["python", "main.py"]
```
Construir la imagen Docker
```yaml
docker build -t <user_docker>/flask_app:v1 .
# Reemplaza <jcruz06> por tu usuario de DockerHub.
# Ejecutar la imagen Docker
docker run -p 5001:5001 <TU_USUARIO_DOCKER>/flask_app:v1
-p 5001:5001 expone el puerto 5001 del contenedor a tu máquina local.

# Listar imágenes y contenedores
# Listar imágenes Docker
docker images

# Listar contenedores corriendo
docker ps
# Detener un contenedor
docker stop <ID_CONTENEDOR>
```
--- 
## 4️⃣ Limpieza

Eliminar todos los contenedores y limpiar imágenes:
```yaml
# Identificador del contenedor
doker ps -a 

# Detener todos los contenedores
docker stop <container_id> $(docker ps -q)

# Eliminar todos los contenedores
docker rm <containder_id>  $(docker ps -a -q)

# Eliminar todas las imágenes
docker rmi <contaner_id>   $(docker images -q)

# subir la imagen a docker hub para preparar archivo manifiesto del microservicio
docker pull <user>/images_name:version
```

---
## 5️⃣ Pruebas de carga local (opcional)

Puedes probar la aplicación con 100 consultas usando un script Python:
import requests

```python
import request 
url = "http://localhost:5001"
for i in range(100):
    r = requests.get(url)
    print(f"Request {i+1}: Status {r.status_code}")
```

De igual manera se implemento el siguiente script:

```python
import requests
import time

url = "http://localhost:5001"
n_requests = 10000
times = []

for i in range(n_requests):
    start = time.time()
    response = requests.get(url)
    end = time.time()
    times.append(end - start)
    print(f"Request #{i+1} - Status: {response.status_code} - Time: {end - start:.4f}s")

print(f"\nPromedio de tiempo por request: {sum(times)/n_requests:.4f}s")
print(f"Tiempo total para {n_requests} requests: {sum(times):.4f}s")
```

```python
# activar ambiente venv para instalar pip request
source venv/bin/activate

pip install request

# Desplegar tester.py
python3 tester.py


```
---

# 6️⃣ Construccion de archivos manifiestos de kubernetes

Primero se genera el archivo manifiesto de los pods en deployment.yaml

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: flask-app
  labels:
    app: flask-app
spec:
  replicas: 3
  selector:
    matchLabels:
      app: flask-app
  template:
    metadata:
      labels:
        app: flask-app
    spec:
      containers:
      - name: flask-app
        image: jcruz06/flask_app_20250831:v1
        imagePullPolicy: IfNotPresent
        ports:
          - containerPort: 5001
```

Aplicar el archivo manifiesto
```yaml
kubectl apply -f deployment.yaml -n flask-appv2
```
Para visualizar los pods creados
```yaml
kubectl get pods -n flask-appv2
```
![alt text](image.png)

Ahora para desplegar un servicio de tipo NodePort aplicamos el siguiente manifiesto:
```yaml
apiVersion: v1
kind: Service
metadata:
  name: flask-app-service
  namespace: flask-appv2
  labels:
    app: flask-app
spec:
  type: NodePort
  selector:
    app: flask-app 
  ports:
    - port: 5001       # Puerto del servicio dentro del cluster
      targetPort: 5001  # Puerto dentro del contenedor
      nodePort: 30004   # Puerto del nodo (expuesto fuera del cluster)
      protocol: TCP
      name: http
```
Visualizar los servicios desplegados

```yaml
kubectl get svc -n flask-appv2
```
![alt text](image-1.png)

Ver el servicio expuesto

```yaml
minikube service flask-app-service -n flask-appv2 --url
```
Un comando que se tiene para la validacion de los puertos que se estan usando es el siguiente:
```yaml
kubectl get svc -A -o jsonpath='{range .items[*]}{.metadata.namespace}{"\t"}{.metadata.name}{"\t"}{.spec.ports[*].nodePort}{"\n"}{end}'
```
![alt text](image-2.png)

Uso de minikube services para acceso mediante url de manera automatica del servicio

```yaml
minikube service flask-app-service -n flask-appv2

```

Escalado con HPA(Horizontal Pod Autoscaler)
```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: flask-app-hpa
  namespace: flask-app
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: flask-app
  minReplicas: 2
  maxReplicas: 5
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 50
```
Para revisar las metricas realizamos un addons del serivcio de minikube
```yaml
minikube addons enable metrics-server
```

Para probar el tunel realizado para la exposicion del app.py, usamos el tunel de minikube
```yaml
minikube service flask-app-service -n flask-appv2
```
Seguido podemos realizar pruebas de peticiones usando el script de python que usamos antes.


