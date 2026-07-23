import os

from fairseq import checkpoint_utils


def get_index_path_from_model(sid):
    index_root = os.getenv("index_root")

    # 🔴 FIX DEFINITIVO: si no hay index, no buscar
    if not index_root or not os.path.isdir(index_root):
        return None

    for root, _, files in os.walk(index_root, topdown=False):
        for name in files:
            if sid in name:
                return os.path.join(root, name)

    return None


def load_hubert(config):
    models, _, _ = checkpoint_utils.load_model_ensemble_and_task(
        ["assets/hubert/hubert_base.pt"],
        suffix="",
    )
    hubert_model = models[0]
    hubert_model = hubert_model.to(config.device)
    if config.is_half:
        hubert_model = hubert_model.half()
    else:
        hubert_model = hubert_model.float()
    return hubert_model.eval()
