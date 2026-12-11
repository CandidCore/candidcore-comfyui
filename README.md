<p align="center"><img src="brand/banner.png" alt="Candidcore" width="100%"></p>

# CANDIDCORE FOR COMFYUI

A ready ComfyUI for RunPod, built to run the Candidcore workflows. Start a pod, install the Candidcore nodes once, and you are working.

Candidcore makes candid, phone-photo-style images of **invented adult characters**, and the tools to finish, plan and post them.

## What is inside

- ComfyUI, pinned to the version the workflows were tested on
- The classic ComfyUI Manager (GPL-3.0), already in the top bar: install missing nodes, update, model manager. Nodes you install with it are kept on your volume, and their Python packages are installed again on every start
- rgthree-comfy (MIT), for the Power Lora Loader in the starter workflow
- ComfyUI Impact Pack (GPL-3.0) and Impact Subpack (AGPL-3.0, with ultralytics), for the detailers in 02 generate
- Python, PyTorch (CUDA 12.8, RTX 4090 and 5090) and ffmpeg

Not inside: the Candidcore nodes and workflows (they come in your download), model files, LoRAs and keys. Those stay on your volume.

## Run it on RunPod

1. RunPod → **Templates** → **New Template**.
2. **Container image:** `ghcr.io/candidcore/candidcore-comfyui:latest`
3. **HTTP port:** `8188`.
4. **Volume mount path:** `/workspace`, with a network volume attached.
5. Deploy a pod from the template and press **Connect to HTTP Service [8188]**.

## Install the Candidcore nodes

**With your link (recommended).** In your copy of the template, add an environment variable `CANDIDCORE_LINK` and paste the download link from your order. On the next start the pod fetches your package, installs the nodes and puts the workflows in the workflow list under **Candidcore**. It only does this again when the link changes, so a new version means a new link.

**By hand.** In the pod's terminal, with `candidcore_nodes.zip` and `install_candidcore.sh` from your download in the current folder:

```bash
bash install_candidcore.sh candidcore_nodes.zip
```

Either way the nodes are kept on your volume and linked in again on every start.

**Models.** The template sets `CANDIDCORE_MODELS` to `base,ideogram,loras,detail` (an older value with `qwen` still works): on the first start the pod downloads everything once to your volume (about 52 GB), in the background while ComfyUI opens. `detail` (about 9.6 GB) holds the models for the detailers in 02 generate. You can set it to fewer groups (for example `base`); press Refresh in ComfyUI when the log says done. The `loras` group needs your own Civitai API token in `CIVITAI_TOKEN`. The `ideogram` group (Ideogram 4.6 dev, for the dataset and the Edit Kit) is gated: accept its licence on huggingface.co/ideogram-ai/Ideogram-4.6-dev-Comfy and put your Hugging Face token in `HF_TOKEN`. Files already on the volume are skipped. For the MiniMax H3 video workflows (05 and 05b) add `,h3,motion`: about 46 GB more, so use a volume of at least 150 GB.

Put your model files in `/workspace/ComfyUI/models/` (the guide lists which files and where each goes). Your images land in `/workspace/ComfyUI/output/Candidcore/`.

## Update the image

Push a change to `main`. GitHub builds the image (`.github/workflows/build.yml`) and tags it `latest` and with the number in `VERSION`.

## Three rules

- Every character is invented and clearly an adult. No real person, no lookalike.
- Nothing here hides that an image is AI-generated. Label your posts where a platform asks for it.
- Your API keys stay on your machine, never in a workflow or an image.

Candidcore is not affiliated with ComfyUI, RunPod, Anthropic or any model author. Their names belong to them, and their terms apply to their software and models.
