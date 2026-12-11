# Candidcore for ComfyUI: a ready ComfyUI for RunPod, built to run the Candidcore workflows.
# The Candidcore nodes and workflows are not in this image: you install them from your download (install_candidcore.sh).
# Models and your own files live on the volume (/workspace), never in the image.

# CUDA 12.8 covers RTX 4090 and RTX 5090 (Blackwell). The small base is enough: the torch wheels bring their own cuDNN and cuBLAS,
# and a smaller image downloads faster when a pod starts.
FROM nvidia/cuda:12.8.1-base-ubuntu24.04

ENV DEBIAN_FRONTEND=noninteractive \
    PIP_NO_CACHE_DIR=1 \
    PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
      python3 python3-venv python3-dev git ffmpeg libgl1 libglib2.0-0 \
      fonts-dejavu-core curl ca-certificates unzip \
    && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/venv
ENV PATH="/opt/venv/bin:${PATH}"
RUN pip install --upgrade pip

# The Ideogram 4.6 nodes (01 dataset, Edit Kit) need ComfyUI 0.48.0 or newer, the MiniMax H3 and Depth Anything 3 nodes (workflows 05 and 05b) 0.47 or newer.
# 0.48.0 is the version the workflows were tested on.
ARG COMFYUI_REF=v0.48.0
RUN git clone https://github.com/comfyanonymous/ComfyUI.git /opt/ComfyUI \
    && cd /opt/ComfyUI && git checkout ${COMFYUI_REF}
WORKDIR /opt/ComfyUI

# Two steps so the pod downloads smaller layers (the CUDA libraries are the heavy part and come in the second step).
RUN pip install --no-deps torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu128
RUN pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu128
RUN pip install -r requirements.txt

# Nodes that belong to the image live in /opt/baseline_nodes. start.sh links them into custom_nodes on the volume,
# so nodes you install later survive a stop and the image's own nodes still update with the image.
RUN mkdir -p /opt/baseline_nodes

# The classic ComfyUI Manager (the blue Manager button in the top bar): install missing nodes, update, model manager.
# GPL-3.0, cloned at build time and pinned. It is a custom node, so ComfyUI is started without --enable-manager.
ARG MANAGER_REF=bd88cffa7166484cbd16c3eba8a5a377a20b01dc
RUN git clone https://github.com/ltdrdata/ComfyUI-Manager.git /opt/baseline_nodes/ComfyUI-Manager \
    && git -C /opt/baseline_nodes/ComfyUI-Manager checkout ${MANAGER_REF} \
    && pip install -r /opt/baseline_nodes/ComfyUI-Manager/requirements.txt \
    && python -c "import git, toml, chardet"

# The Manager's dialogs come out transparent in the current ComfyUI frontend; this small node gives them a background.
COPY ui_fix /opt/baseline_nodes/candidcore_ui_fix

# rgthree-comfy (MIT) gives the Power Lora Loader that one starter workflow uses.
ARG RGTHREE_REF=bc48c6aaeca87bedbc14245d89f9bc6be37a630e
RUN git clone https://github.com/rgthree/rgthree-comfy.git /opt/baseline_nodes/rgthree-comfy \
    && git -C /opt/baseline_nodes/rgthree-comfy checkout ${RGTHREE_REF} \
    && if [ -f /opt/baseline_nodes/rgthree-comfy/requirements.txt ]; then pip install -r /opt/baseline_nodes/rgthree-comfy/requirements.txt; fi

# Impact Pack (GPL-3.0) and Impact Subpack (AGPL-3.0, ultralytics) run the detailers in 02 generate: the Candidcore detailer nodes call them by name.
ARG IMPACT_REF=429d0159ad429e64d2b3916e6e7be9c22d025c3c
ARG SUBPACK_REF=50c7b71a6a224734cc9b21963c6d1926816a97f1
RUN git clone https://github.com/ltdrdata/ComfyUI-Impact-Pack.git /opt/baseline_nodes/ComfyUI-Impact-Pack \
    && git -C /opt/baseline_nodes/ComfyUI-Impact-Pack checkout ${IMPACT_REF} \
    && pip install -r /opt/baseline_nodes/ComfyUI-Impact-Pack/requirements.txt \
    && git clone https://github.com/ltdrdata/ComfyUI-Impact-Subpack.git /opt/baseline_nodes/ComfyUI-Impact-Subpack \
    && git -C /opt/baseline_nodes/ComfyUI-Impact-Subpack checkout ${SUBPACK_REF} \
    && pip install -r /opt/baseline_nodes/ComfyUI-Impact-Subpack/requirements.txt

# Fail the build if torch or the libraries the nodes use cannot import.
RUN python -c "import torch, PIL, scipy, av, ultralytics, segment_anything; print('torch', torch.__version__)"

RUN find /opt/ComfyUI -name "__pycache__" -type d -prune -exec rm -rf {} + || true

COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 8188
ENTRYPOINT ["/start.sh"]
