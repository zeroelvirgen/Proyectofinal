//
//  PistaEncontradaView.swift
//  Shimeji
//
//  Created by alumno on 5/22/26.
//

import SwiftUI

struct PistaEncontradaView: View {
    @Environment(ControladorAplicacion.self) var controlador
    
    var numeroPista: Int = 1
    
    var body: some View {
        VStack(spacing: 25) {
            Spacer()
        
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)
            
            Text("¡Pista Localizada!")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Has llegado con éxito a las coordenadas de la Pista \(numeroPista) en el campus.")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            
            Spacer()
            
            // Botón para continuar y regresar a la cámara AR
            Button(action: {
                // Quitamos la pantalla del arreglo usando tu lógica del controlador
                controlador.pantallas_emergentes.removeAll { $0 == .pistaEncontrada }
            }) {
                Text("Continuar Misión")
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    PistaEncontradaView()
        .environment(ControladorAplicacion())
}
