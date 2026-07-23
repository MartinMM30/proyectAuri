import os
import time
import tempfile
import torch
import soundfile as sf

from fastapi import FastAPI, UploadFile, File, HTTPException
from fastapi.responses import FileResponse

from configs.config import Config
from infer.modules.vc.modules import VC

# =====================================================
# FASTAPI
# =====================================================
app = FastAPI(title="Auri RVC Service")

# =====================================================
# CUDA CHECK
# =====================================================
if not torch.cuda.is_available():
    raise RuntimeError("❌ CUDA no disponible")

DEVICE = "cuda"
print("🔥 CUDA:", torch.cuda.get_device_name(0))

# =====================================================
# PATHS
# =====================================================
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
MODELS_DIR = os.path.join(BASE_DIR, "models")

# Carpeta de pruebas final
TEST_DIR = r"D:\auri\TEST"
os.makedirs(TEST_DIR, exist_ok=True)

# Variables de entorno requeridas por RVC
os.environ["rmvpe_root"] = os.path.join(
    BASE_DIR, "infer", "lib", "rmvpe"
).replace("\\", "/")

os.environ["weight_root"] = MODELS_DIR.replace("\\", "/")

# =====================================================
# RVC INIT
# =====================================================
config = Config()
config.device = DEVICE
config.is_half = True  # RTX 3080 → FP16 ✔

vc = VC(config)

MODEL_NAME = "auri_gf_48k.pth"
INDEX_PATH = os.path.join(
    MODELS_DIR,
    "trained_IVF306_Flat_nprobe_1_auri_gf_48k.index"
).replace("\\", "/")

# =====================================================
# STARTUP
# =====================================================
@app.on_event("startup")
def startup():
    vc.get_vc(MODEL_NAME)
    print("✅ Modelo RVC cargado:", MODEL_NAME)
    print("📂 Carpeta de salida:", TEST_DIR)

# =====================================================
# ENDPOINT RVC
# =====================================================
@app.post("/rvc")
async def rvc_endpoint(file: UploadFile = File(...)):
    if not file.filename:
        raise HTTPException(status_code=400, detail="Archivo requerido")

    # -------------------------------------------------
    # Guardar audio de entrada temporal
    # -------------------------------------------------
    with tempfile.NamedTemporaryFile(delete=False, suffix=".wav") as f:
        f.write(await file.read())
        input_path = f.name

    # -------------------------------------------------
    # Inferencia RVC (CONFIG CORRECTA)
    # -------------------------------------------------
    info, result = vc.vc_single(
        sid=0,                  # 🔑 ÚNICO speaker válido
        input_audio_path=input_path,
        f0_up_key=1,             # compensación mínima
        f0_file=None,
        f0_method="rmvpe",
        file_index=INDEX_PATH,
        file_index2="",
        index_rate=0.85,         # no forzar identidad
        filter_radius=1,         # menos suavizado
        resample_sr=0,
        rms_mix_rate=0.25,
        protect=0.35,             # 🔑 PROTEGER formantes
    )



    # Limpieza del input temporal
    try:
        os.remove(input_path)
    except:
        pass

    # -------------------------------------------------
    # Validaciones fuertes
    # -------------------------------------------------
    if result is None:
        raise HTTPException(status_code=500, detail=info)

    tgt_sr, audio = result

    if audio is None or len(audio) == 0:
        raise HTTPException(
            status_code=500,
            detail=f"RVC devolvió audio vacío.\n{info}"
        )

    # -------------------------------------------------
    # DEBUG CLAVE
    # -------------------------------------------------
    print(
        "OUT:",
        audio.dtype,
        audio.shape,
        audio.min(),
        audio.max(),
        tgt_sr
    )

    # -------------------------------------------------
    # Guardar WAV FINAL (audio YA es int16)
    # -------------------------------------------------
    ts = int(time.time() * 1000)
    output_path = os.path.join(TEST_DIR, f"auri_rvc_test_{ts}.wav")

    # ❗ NO usar subtype PCM_16 (ya es int16)
    sf.write(output_path, audio, tgt_sr)

    print("🎧 WAV guardado en:", output_path)
    print("📦 Tamaño:", os.path.getsize(output_path) / 1024, "KB")

    return FileResponse(
        output_path,
        media_type="audio/wav",
        filename=os.path.basename(output_path)
    )

# =====================================================
# MAIN
# =====================================================
if __name__ == "__main__":
    import uvicorn

    uvicorn.run(
        "rvc_service:app",
        host="0.0.0.0",
        port=8899,
        reload=False,
    )
