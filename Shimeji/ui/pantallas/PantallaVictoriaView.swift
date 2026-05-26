//
//  PantallaVictoriaView.swift
//  Shimeji
//
//  Created by alumno on 5/22/26.
//

import SwiftUI

struct PantallaVictoriaView: View {
    @Environment(ControladorAplicacion.self) var controlador
    
    var body: some View {
        VStack(spacing: 25) {
            Spacer()
            
            // Icono de trofeo con efecto de sombra
            Image(systemName: "trophy.fill")
                .font(.system(size: 90))
                .foregroundColor(.yellow)
                .shadow(color: .yellow.opacity(0.3), radius: 10, x: 0, y: 5)
            
            Text("¡Misión Concluida!")
                .font(.largeTitle)
                .fontWeight(.black)
                .multilineTextAlignment(.center)
            
            Text("Has localizado con éxito todos los puntos de control en el campus. El sistema de geolocalización está sincronizado.")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            
            Spacer()
            
            Button(action: {
                // Quitamos la pantalla de victoria del arreglo global
                controlador.pantallas_emergentes.removeAll { $0 == .victoria }
            }) {
                Text("Finalizar Desafío")
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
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
    PantallaVictoriaView()
        .environment(ControladorAplicacion())
}
