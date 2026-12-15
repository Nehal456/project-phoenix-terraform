# Project 12: Event-Driven AIOps Pipeline with Kafka

## Objective
Decouple the Flask app from the AIOps analyzer using Apache Kafka, so events survive even if the consumer is offline. Feed API events to Google Gemini for automated Root Cause Analysis (RCA).

## Architecture
Flask App (Producer) -> Kafka Topic app-logs -> Python AIOps (Consumer) -> Gemini API -> RCA output

- Producer: Flask publishes API_HIT events on each / request, with producer.flush(timeout=3) for delivery guarantee.
- Broker: Apache Kafka 4.x running in KRaft mode via Docker Compose (no ZooKeeper).
- Consumer: analyzer.py reads from app-logs and sends payloads to gemini-3.5-flash-lite.
- Retention: Kafka retains events for 7 days by default, so no data is lost if consumer is offline.

## Dual Listener Configuration (the key lesson)
Kafka is configured with two listeners because pods and WSL host live in different networks:

- INTERNAL 172.18.0.1:9092 -> used by pods inside Kind (Docker bridge gateway)
- EXTERNAL localhost:9094 -> used by the WSL-host consumer
- Why dual? Kafka advertises the listener address in metadata. If only one is advertised, either the pod or the host consumer cannot consume.

## Troubleshooting Log (Interview Gold)

1. Kafka pod on Kubernetes stuck Pending -> memory constraint -> pivoted to Docker Compose locally.
2. Pods in CrashLoopBackOff, ModuleNotFoundError: No module named kafka -> kafka-python missing from image -> added to requirements.txt and rebuilt with --no-cache.
3. SyntaxError invalid syntax on line 1 -> bash heredoc command accidentally pasted into app.py inside pod -> rewrote app.py cleanly, rebuilt with new tag.
4. Flask logs missing Kafka send line -> Python stdout block-buffered -> set PYTHONUNBUFFERED=1 in Dockerfile (best practice) and verified logs.
5. curl returned 500/empty and producer failed -> localhost:9092 not reachable from pods -> changed bootstrap_servers to 172.18.0.1:9092.
6. Consumer on WSL stuck on Listening forever -> Kafka advertised 172.18.0.1:9092 unreachable from WSL host -> configured dual listeners and pointed consumer to localhost:9094.
7. Producer sends but event delayed/lost -> async batching -> added producer.flush(timeout=3) after each send.

## Verification (Proof)
- From inside pod:
  kubectl exec deployment/devops-app -- python -c "import socket; print('CONNECTED'); socket.create_connection(('172.18.0.1',9092),3).close()"
  Expected: CONNECTED
- Trigger event:
  curl http://172.23.10.140:8086
  Expected: {"message":"Hello from the Real DevOps Project!","source":"database","status":"success"}
- Consumer terminal output:
  Received Event: {'event': 'API_HIT', 'endpoint': '/', 'status': 'success'}
  Sending Kafka event to Gemini for RCA...
  AI ANALYSIS: A standard root endpoint request was successfully processed by the API.

## Interview Talking Points
- Kafka advertised listener is the classic Kafka gotcha: it must be the address the client can reach, not the broker bind address.
- Decoupling = resilience: if Gemini is down, events stay queued in Kafka for 7 days; consumer catches up later.
- Flush is essential in request-scoped producer code, otherwise messages may sit in buffer and be dropped.
- Dual listeners allow both Kubernetes pods and host-side tools to use the same broker, similar to EKS internal/external ALBs.

## Final Verification (End-to-End Proof)

Producer (Flask pod) log excerpt:
  ✅ Sent event to Kafka!
  ⚠️ Redis is down (Error -5 ...). Falling back to Database.
  127.0.0.1 - - "GET / HTTP/1.1" 200 -

Consumer (WSL host) log excerpt:
  👂 Listening for events on Kafka topic 'app-logs'...
  📥 Received Event: {'event': 'API_HIT', 'endpoint': '/', 'status': 'success'}
  🧠 Sending Kafka event to Gemini for RCA...
  🤖 AI ANALYSIS: A standard health check or root endpoint request succeeded, indicating nominal service availability.

Conclusion: Full event-driven pipeline verified end-to-end
(Flask producer -> Kafka broker -> WSL consumer -> Gemini RCA).
Producer and consumer use different Kafka listeners because they live in different networks
(Kubernetes pod vs WSL host), proving the dual-listener configuration is required.
