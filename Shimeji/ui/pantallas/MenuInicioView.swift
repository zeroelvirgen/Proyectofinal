//
//  inicio.swift
//  Shimeji
//
//  Created by alumno on 5/18/26.
//

import SwiftUI

struct MenuInicioView: View {
    @Environment(ControladorAplicacion.self) var controlador
    
    @State private var juegoIniciado: Bool = false
    
    var body: some View {
        Group {
            if juegoIniciado {
               Inicio()
                
                
            } else {
                VStack(spacing: 30) {
                    Spacer()
                    

                    Text("PROYECTO CULERO")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Text("Placeholder del Menu Principal")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    VStack(spacing: 15) {
                        
                        Button(action: {

                            juegoIniciado = true
                        }) {
                            Text("Pushale start")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                        

                        Button(action: {
                            print("Pinche juego culero el usuario se salio")

                        }) {
                            Text("Salir")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                        
                    }
                    .padding(.horizontal, 40)
                    
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemBackground))
            }
        }
    }
}


#Preview {
    MenuInicioView()
        .environment(ControladorAplicacion())
}
