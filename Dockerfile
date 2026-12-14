FROM python:3.13.0-alpine3.20

WORKDIR /app

COPY sum.py /app/sum.py

# Keep the container running in the background for Jenkins
CMD ["tail", "-f", "/dev/null"]