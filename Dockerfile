FROM nvidia/cuda:12.8.1-cudnn-runtime-ubuntu24.04

ENV LANG=C.UTF-8
ENV DEBIAN_FRONTEND=noninteractive

WORKDIR /usr/src

# Install Python and build dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        python3 \
        python3-pip \
        python3-venv \
        git \
    && rm -rf /var/lib/apt/lists/*

# Create venv and install wyoming-piper
RUN python3 -m venv .venv && \
    .venv/bin/pip3 install --no-cache-dir -U setuptools wheel && \
    .venv/bin/pip3 install --no-cache-dir \
        'wyoming-piper[zeroconf,zh]>=2.2,<3'

# Replace onnxruntime (CPU) with onnxruntime-gpu (CUDA)
RUN .venv/bin/pip3 uninstall -y onnxruntime && \
    .venv/bin/pip3 install --no-cache-dir onnxruntime-gpu

EXPOSE 10200

COPY docker_run.sh ./

ENTRYPOINT ["bash", "docker_run.sh"]
