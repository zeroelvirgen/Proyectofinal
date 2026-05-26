import SwiftUI
import Observation
import FirebaseFirestore

// =========================================================
// 1. BASE DE DATOS DE PERSONAJES (Diccionario)
// =========================================================
struct PerfilPersonaje {
    let nombre: String
    let historia: String
    let personalidad: String
}

class BaseDeDatosPersonajes {
    static let catalogo: [String: PerfilPersonaje] = [
        "companero_principal": PerfilPersonaje(
            nombre: "Shimeji",
            historia: "Tu compañero de desarrollo constante.",
            personalidad: "Amigable, sarcástico y muy eficiente."
        ),
        "npc_biblioteca": PerfilPersonaje(
            nombre: "Holograma Biblioteca",
            historia: "Antiguo guardián de los archivos digitales de la UACJ.",
            personalidad: "Misteriosa, habla con tecnicismos y acertijos."
        )
    ]
}

// =========================================================
// 2. CONTROLADOR DEL CHAT
// =========================================================
@Observable
class ControladorChat {
    var npcActivo: String = "companero_principal"
    var mensajesActuales: [Mensaje] = []
    
    // 👇 Agregamos la instancia de la máquina de estados
    var gestorEstados = PersonajeGestorEstados()
    
    func cambiarConversacion(a nuevoNPC: String) {
        self.npcActivo = nuevoNPC
        self.mensajesActuales.removeAll()
        cargarHistorialDesdeFirebase(para: nuevoNPC)
    }
    
    func enviarMensaje(_ texto: String) async {
        let db = Firestore.firestore()
        let perfil = BaseDeDatosPersonajes.catalogo[npcActivo] ?? BaseDeDatosPersonajes.catalogo["companero_principal"]!
        
        // 👇 Extraemos el contexto EN VIVO de la máquina de estados
        let datosEstado = gestorEstados.generar_contexto_textual()
        
        let mensajeUsuario = Mensaje(rol: "user", contenido: texto)
        await MainActor.run {
            self.mensajesActuales.append(mensajeUsuario)
        }
        
        // 👇 Fusionamos el perfil estático con los estados dinámicos
        let peticion: [String: Any] = [
            "estado": "creacion",
            "mensaje": texto,
            "contexto": [
                "historia": perfil.historia,
                "personalidad": perfil.personalidad,
                "npc_nombre": perfil.nombre,
                "estado_actual": datosEstado.estado_actual,             // ¡Nuevo!
                "estados_disponibles": datosEstado.estados_disponibles, // ¡Nuevo!
                "descripcion": datosEstado.descripcion                  // ¡Nuevo!
            ],
            "timestamp": FieldValue.serverTimestamp()
        ]
        
        do {
            let ref = try await db.collection("peticiones").addDocument(data: peticion)
            var escuchador: ListenerRegistration? = nil
            
            escuchador = ref.addSnapshotListener { snapshot, error in
                guard let doc = snapshot, doc.exists,
                      let datos = doc.data(),
                      datos["estado"] as? String == "resultado" else { return }
                
                let respuestaIA = datos["respuesta"] as? String ?? "Error al leer respuesta."
                let mensajeIA = Mensaje(rol: "assistant", contenido: respuestaIA)
                
                // 👇 Detectamos si la IA ordenó un cambio de estado
                if let comando = datos["comando_a_ejecutar"] as? [String: Any],
                   let tipo = comando["tipo"] as? String,
                   let carga = comando["carga_util"] as? String {
                    
                    if tipo == "cambiar_estado" {
                        self.gestorEstados.recibir_comando_ia(nuevo_estado: carga)
                    }
                }
                
                DispatchQueue.main.async {
                    self.mensajesActuales.append(mensajeIA)
                    // ref.delete()
                    escuchador?.remove()
                }
            }
        } catch {
            print("Error enviando petición a Firebase: \(error)")
        }
    }
    
    private func cargarHistorialDesdeFirebase(para npc: String) {
        print("Cargando historial de \(npc)...")
    }
}
