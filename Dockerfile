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