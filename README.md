# Auri - Asistente Virtual Inteligente 🤖🎙️

Auri es un asistente virtual multimodal enfocado en el procesamiento de lenguaje natural y la interacción conversacional fluida. Este proyecto integra modelos de inteligencia artificial para el reconocimiento y síntesis de voz, estructurado bajo una arquitectura de servicios separados para garantizar escalabilidad y rendimiento.

## 🚀 Tecnologías y Herramientas

*   **Frontend:** Flutter / Dart (Aplicación multiplataforma)
*   **Backend:** Python
*   **Inteligencia Artificial:** 
    *   *Whisper (OpenAI)* para Speech-to-Text (STT)
    *   *RVC (Retrieval-based Voice Conversion)* para Text-to-Speech (TTS) y procesamiento de voz.
*   **Base de Datos / Backend-as-a-Service:** Firebase (Gestión de estados, autenticación y base de datos NoSQL)

## ✨ Estructura del Proyecto

El repositorio está modularizado en tres componentes principales:

*   `auri_app/`: Contiene la interfaz de usuario y la lógica del cliente desarrollada en Flutter.
*   `auri_backend_whisper/`: Microservicio en Python encargado de transcribir el audio del usuario a texto con alta precisión.
*   `auri_rvc_service/`: Módulo dedicado al procesamiento profundo de audio y generación de voz sintética.

## 🔒 Notas de Configuración y Seguridad

Para garantizar las buenas prácticas de desarrollo y respetar los límites de almacenamiento del repositorio:

1.  **Credenciales:** Los archivos de configuración de acceso a Firebase (ej. `firebase-adminsdk.json`) han sido excluidos de este repositorio público por motivos de seguridad.
2.  **Modelos de IA:** Los archivos de pesos neuronales (`.pt`, `.pth`) que superan los 100 MB no se incluyen en el control de versiones. Para ejecutar el entorno local, es necesario descargar y colocar los modelos correspondientes en las carpetas de `assets`/`weights`.

---
*Desarrollado por [Martin Stward Mendez Mayorga](https://github.com/MartinMM30)*
