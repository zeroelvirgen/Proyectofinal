//
//  chat_gato_en_frances.swift
//  Shimeji
//
//  Created by Jadzia Galletas on 04/05/26.
//
import SwiftUI

struct ChatView: View {
    @Environment(ControladorAplicacion.self) var controlador
    @Environment(ControladorChat.self) var controladorChat
    
    static let nombre = PantallasDisponibles.ataque
    
    @State var mensaje_a_enviar: String = ""
    
    // Obtenemos solo el último mensaje de Shimeji para mantener el tamaño compacto
    var ultimaRespuesta: String {
        controladorChat.mensajesActuales.last(where: { $0.remitente != "user" })?.texto ?? "¡Hola! Estoy en línea."
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            
            // 1. Burbuja de respuesta de Shimeji
            HStack(alignment: .top) {
                Image(systemName: "cpu")
                    .foregroundColor(.cyan)
                
                Text(ultimaRespuesta)
                    .font(.subheadline)
                    .bold()
                    .foregroundColor(.white)
                    .lineLimit(3) // Límite de líneas para que un texto largo no crezca demasiado
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.black.opacity(0.6))
            .cornerRadius(12)
            
            // 2. Barra de entrada y botón de envío
            HStack {
                TextField("Habla con Shimeji...", text: $mensaje_a_enviar)
                    .textFieldStyle(PlainTextFieldStyle())
                    .padding(10)
                    .background(Color.white.opacity(0.9))
                    .cornerRadius(10)
                    .foregroundColor(.black)
                  
                Button {
                    guard !mensaje_a_enviar.isEmpty else { return }
                    Task {
                        await controladorChat.enviarMensaje(mensaje_a_enviar)
                        mensaje_a_enviar = ""
                    }
                } label: {
                    Image(systemName: "paperplane.fill")
                        .padding(12)
                        .background(mensaje_a_enviar.isEmpty ? Color.gray : Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .disabled(mensaje_a_enviar.isEmpty)
            }
        }
        .padding(12)
        .background(.ultraThinMaterial) // Fondo translúcido moderno tipo HUD
        .cornerRadius(16)
        .padding(.horizontal)
        // 3. ESTO ES CLAVE: Fuerza a la vista a ocupar solo su espacio natural, sin estirarse
        .fixedSize(horizontal: false, vertical: true)
        .onAppear {
            controladorChat.cambiarConversacion(a: "companero_principal")
        }
    }
}

#Preview {
    ChatView()
        .environment(ControladorAplicacion())
        .environment(ControladorChat())
}
