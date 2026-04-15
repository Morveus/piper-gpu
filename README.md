# piper-gpu

CUDA-accelerated [Wyoming Piper](https://github.com/rhasspy/wyoming-piper) TTS — drop-in replacement for `rhasspy/wyoming-piper` with GPU inference.

## What this does

The official Piper image runs inference on CPU via `onnxruntime`. This image swaps it for `onnxruntime-gpu`, running on NVIDIA CUDA instead. Same Wyoming protocol, same voices, same arguments — just faster.

**Docker Hub:** [`morveus/piper-gpu`](https://hub.docker.com/r/morveus/piper-gpu)

## Quick start

```bash
docker run --gpus all -p 10200:10200 -v piper-data:/data \
    morveus/piper-gpu --voice en_US-lessac-medium
```

Voices are downloaded automatically on first run to `/data`.

## Kubernetes

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: piper-gpu
spec:
  replicas: 1
  template:
    spec:
      runtimeClassName: nvidia
      containers:
        - name: piper
          image: morveus/piper-gpu:latest
          args: ["--voice", "en_US-lessac-medium"]
          ports:
            - containerPort: 10200
          volumeMounts:
            - name: data
              mountPath: /data
          resources:
            limits:
              nvidia.com/gpu: "1"
      volumes:
        - name: data
          persistentVolumeClaim:
            claimName: piper-data
```

## Base image

- `nvidia/cuda:12.8.1-cudnn-runtime-ubuntu24.04`
- Python 3 venv with `wyoming-piper` + `onnxruntime-gpu`
- Requires NVIDIA Container Toolkit on the host

## License

Same as upstream: [MIT](https://github.com/rhasspy/wyoming-piper/blob/master/LICENSE.md)
