import time
import json
import uuid
import logging
import requests
import firebase_admin
from firebase_admin import credentials, firestore

# ------------------------------------------------------------------------------------
# Configuración y Catálogo de Perfiles
# ------------------------------------------------------------------------------------
RUTA_CREDENCIALES = "prueba_bdd.json"
COLECCION_PETICIONES = "peticiones"
URL_LM_STUDIO = "http://localhost:1234/v1/chat/completions"
MODELO_LM = "local-model"
REINTENTOS_MAXIMOS = 2
INTERVALO_CONSULTA = 5

# Diccionario maestro de personalidades (Aquí puedes agregar todos tus NPCs)
PERFILES_NPC = {
    "companero_principal": {
        "nombre": "Shimeji",
        "historia": "Tu compañero de desarrollo constante.",
        "personalidad": "Amigable, sarcástico y muy eficiente.",
        "tono": "Informal, directo y lleno de bromas técnicas."
    },
    "npc_biblioteca": {
        "nombre": "Holograma Biblioteca",
        "historia": "Antiguo guardián de los archivos digitales de la UACJ.",
        "personalidad": "Misteriosa, habla con tecnicismos y acertijos.",
        "tono": "Solemne, pausado y algo enigmático."
    },
    "npc_comerciante": {
        "nombre": "Don Cactilio",
        "historia": "Un vendedor ambulante que viaja por el desierto de Juárez.",
        "personalidad": "Distraído, entusiasta, siempre intenta vender cosas inútiles.",
        "tono": "Muy animado, usa muchas muletillas y cambia de tema constantemente."
    }
}

# ------------------------------------------------------------------------------------
# Inicialización
# ------------------------------------------------------------------------------------
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
logger = logging.getLogger("puente_lmstudio")

credenciales = credentials.Certificate(RUTA_CREDENCIALES)
firebase_admin.initialize_app(credenciales)
base_de_datos = firestore.client()

# ------------------------------------------------------------------------------------
# Funciones auxiliares
# ------------------------------------------------------------------------------------
def construir_instrucciones_sistema(contexto: dict) -> str:
    # Seleccionar perfil dinámicamente
    npc_id = contexto.get("npc_id", "companero_principal")
    perfil = PERFILES_NPC.get(npc_id, PERFILES_NPC["companero_principal"])

    instrucciones = (
        f"Eres {perfil['nombre']}.\n"
        f"Historia: {perfil['historia']}\n"
        f"Personalidad: {perfil['personalidad']}\n"
        f"Tu tono de voz es: {perfil['tono']}\n"
        f"Estado emocional actual: {contexto.get('estado_actual', 'Neutro')}\n"
        f"Descripción técnica del estado actual: {contexto.get('descripcion', 'Ninguna')}\n\n"
        f"Responde al usuario siendo fiel a tu personalidad e historia.\n"
        f"Tu respuesta debe ser EXCLUSIVAMENTE un objeto JSON válido con esta estructura:\n"
        f'{{"respuesta": "tu diálogo aquí", "comando": {{"tipo": "cambiar_estado", "carga_util": "NOMBRE_ESTADO_DEL_GESTOR"}}}}\n'
        f"Si no es necesario cambiar de estado, envía 'comando': null.\n"
        f"IMPORTANTE: Si el usuario es agresivo y tienes un estado 'Enojado', cámbiate a ese estado."
    )
    return instrucciones

def consultar_modelo(instrucciones_sistema: str, mensaje_usuario: str) -> dict:
    encabezados = {"Content-Type": "application/json"}
    carga_util = {
        "model": MODELO_LM,
        "messages": [
            {"role": "system", "content": instrucciones_sistema},
            {"role": "user", "content": mensaje_usuario}
        ],
        "temperature": 0.7,
        "max_tokens": 500,
        "stream": False
    }

    for intento in range(1, REINTENTOS_MAXIMOS + 1):
        try:
            respuesta_http = requests.post(URL_LM_STUDIO, headers=encabezados, json=carga_util, timeout=30)
            respuesta_http.raise_for_status()
            datos = respuesta_http.json()
            texto_generado = datos["choices"][0]["message"]["content"]
            
            inicio = texto_generado.find('{')
            fin = texto_generado.rfind('}')
            if inicio == -1 or fin == -1: raise ValueError("JSON no encontrado")
            return json.loads(texto_generado[inicio: fin + 1])
        except Exception as error:
            logger.error(f"Intento {intento} fallido: {error}")
            time.sleep(1)
    return {"respuesta": "...", "comando": None}

def procesar_peticion(documento_referencia, datos_peticion: dict):
    contexto = datos_peticion.get("contexto", {})
    mensaje_original = datos_peticion.get("mensaje", "")
    
    prompt_sistema = construir_instrucciones_sistema(contexto)
    resultado_ia = consultar_modelo(prompt_sistema, mensaje_original)
    
    actualizacion = {
        "estado": "resultado",
        "respuesta": resultado_ia.get("respuesta", "...")
    }
    
    if resultado_ia.get("comando"):
        actualizacion["comando_a_ejecutar"] = {
            "tipo": resultado_ia["comando"].get("tipo"),
            "carga_util": resultado_ia["comando"].get("carga_util")
        }
        
    documento_referencia.update(actualizacion)
    logger.info("✅ Petición completada.")

def puente():
    logger.info("🌉 Puente Shimeji iniciado...")
    while True:
        documentos = base_de_datos.collection(COLECCION_PETICIONES).where("estado", "==", "creacion").limit(5).stream()
        for doc in documentos:
            procesar_peticion(doc.reference, doc.to_dict())
        time.sleep(INTERVALO_CONSULTA)

if __name__ == "__main__":
    puente()
