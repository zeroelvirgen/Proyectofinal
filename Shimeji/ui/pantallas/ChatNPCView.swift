import SwiftUI

struct ChatNPCView: View {
    @Environment(ControladorAplicacion.self) var controlador
    @Environment(ControladorChat.self) var controladorChat
    
    static let nombre = PantallasDisponibles.ataque
    
    @State var mensaje_a_enviar: String = ""
    
    // 👈 ESTA VARIABLE BUSCA EL NOMBRE REAL EN TU CATÁLOGO
    var nombreNPCActual: String {
        BaseDeDatosPersonajes.catalogo[controladorChat.npcActivo]?.nombre ?? "Personaje"
    }
    
    var body: some View {
        VStack(spacing: 0) {
            
            // ==========================================
            // 1. ENCABEZADO TOTALMENTE DINÁMICO
            // ==========================================
            HStack {
                VStack(alignment: .leading) {
                    Text("Intercomunicador cercano")
                        .font(.caption)
                        .foregroundColor(.gray)
                    // Muestra el nombre limpio (Ej: "Holograma Biblioteca")
                    Text(nombreNPCActual)
                        .font(.headline)
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                Button {
                    // Solo removemos la pantalla emergente, respetando el estado actual
                    withAnimation {
                        controlador.pantallas_emergentes.removeAll { $0 == .chatNPC }
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title)
                        .foregroundColor(.gray.opacity(0.8))
                }
            }
            .padding()
            .background(Color(UIColor.secondarySystemBackground))
            
            Divider()
            
            // ==========================================
            // 2. ÁREA DE MENSAJES (BURBUJAS DE CHAT)
            // ==========================================
            ScrollView {
                LazyVStack(spacing: 12) {
                    if controladorChat.mensajesActuales.isEmpty {
                        Text("Inicia la conversación con \(nombreNPCActual)...")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .padding(.top, 20)
                    }
                    
                    ForEach(controladorChat.mensajesActuales) { mensaje in
                        HStack {
                            if mensaje.remitente == "user" { Spacer() }
                            
                            Text(mensaje.texto)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(mensaje.remitente == "user" ? Color.blue : Color.purple.opacity(0.8))
                                .foregroundColor(.white)
                                .cornerRadius(16)
                            
                            if mensaje.remitente != "user" { Spacer() }
                        }
                    }
                }
                .padding()
            }
            .frame(maxHeight: 300)
            
            Divider()
            
            // ==========================================
            // 3. BARRA DE ESCRITURA Y ENVÍO
            // ==========================================
            HStack(spacing: 12) {
                TextField("Escribe un mensaje...", text: $mensaje_a_enviar)
                    .padding(10)
                    .background(Color(UIColor.tertiarySystemFill))
                    .cornerRadius(20)
                
                Button {
                    guard !mensaje_a_enviar.isEmpty else { return }
                    Task {
                        await controladorChat.enviarMensaje(mensaje_a_enviar)
                        mensaje_a_enviar = ""
                    }
                } label: {
                    Image(systemName: "paperplane.fill")
                        .foregroundColor(.white)
                        .padding(10)
                        .background(mensaje_a_enviar.isEmpty ? Color.gray : Color.blue)
                        .clipShape(Circle())
                }
                .disabled(mensaje_a_enviar.isEmpty)
            }
            .padding()
            .background(Color(UIColor.secondarySystemBackground))
            
        }
        .background(Color(UIColor.systemBackground))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.2), radius: 15, x: 0, y: 8)
        .padding(.horizontal)
    }
}

#Preview {
    ChatNPCView()
        .environment(ControladorAplicacion())
        .environment(ControladorChat())
}
