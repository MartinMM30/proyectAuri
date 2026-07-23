import os
import soundfile as sf
import librosa
import numpy as np


def load_audio(path, target_sr):
    """
    Carga audio de forma correcta (estilo WebUI RVC):
    - Lee WAV con header
    - Convierte a mono
    - Resamplea SOLO si hace falta
    """

    if not os.path.exists(path):
        raise RuntimeError(f"Audio file not found: {path}")

    audio, sr = sf.read(path, dtype="float32")

    # Convertir a mono si es estéreo
    if audio.ndim == 2:
        audio = audio.mean(axis=1)

    # Hubert requiere 16k
    if sr != target_sr:
        audio = librosa.resample(
            audio,
            orig_sr=sr,
            target_sr=target_sr,
            res_type="kaiser_best"
        )

    return audio


def wav2(*args, **kwargs):
    """
    Stub de compatibilidad para imports antiguos.
    No se usa en este servicio.
    """
    raise NotImplementedError("wav2 no está habilitado en este servicio")
