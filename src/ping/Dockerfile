FROM python:3.14-slim

WORKDIR /usr/src/app

COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

COPY . ./ping

EXPOSE 50051
CMD ["python", "-m", "ping.server"]
