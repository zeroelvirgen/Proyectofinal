//
//  ContentView.swift
//  Shimeji
//
//  Created by Jadzia Galletas on 13/04/26.
//

import SwiftUI
import RealityKit
import mundo_virtual

struct UbicacionPista: Identifiable {
    let id: Int
    let latitud: Double
    let longitud: Double
}

struct Inicio: View {
    @State var lejitud: Float = 0
    @Environment(ControladorAplicacion.self) var controlador
    @Environment(ControladorChat.self) var controladorChat
    @State private var gestorGPS = GestorGPS()
    
    let listaPistas: [UbicacionPista] = [
        UbicacionPista(id: 1, latitud: 31.74251627870685, longitud: -106.4320438112905),
        UbicacionPista(id: 2, latitud: 31.743352968589846, longitud: -106.43192816623883),
        UbicacionPista(id: 3, latitud: 31.74283270277283, longitud: -106.43062801206847)
    ]
    
    @State private var pistasCompletadas: Set<Int> = []
    @State private var pistaActualDetectada: Int = 1
    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .bottom) {
                Rectangle()
                    .fill(Color.black)  	
                
                switch controlador.estado {
                case .inciando:
                    Text("Cargando aplciacion, por favor espera")
                        .foregroundStyle(Color.red)
                    
                case .todo_cargado:
                    ZStack(alignment: .bottom) {
                        RealityView { raiz_de_escena in
                            raiz_de_escena.camera = .spatialTracking
                            raiz_de_escena.add(controlador.raiz_escena)
                            for ancla in controlador.entidades_ancla {
                                raiz_de_escena.add(ancla)
                            }
                        }
                        .gesture(
                            SpatialTapGesture().targetedToAnyEntity().onEnded({ entidad in
                                print("[Inicio:gesture] \(entidad.entity.name)")
                                controlador.actualizar_estados(.entidad, .so_on_so_on)
                            })
                        )
                        .task {
                            await controlador.servicio_ar()
                        }
                        
                        // CHAT PRINCIPAL (Tu compañero de siempre)
                        ChatView()
                        
                        // POPUP: CIFRADO CÉSAR
                        if controlador.pantallas_emergentes.contains(.cifradoCesar) {
                            CifradoCesarView()
                                .frame(height: 380)
                                .background(Color(.systemBackground))
                                .cornerRadius(20)
                                .shadow(radius: 10)
                                .padding()
                                .transition(.move(edge: .bottom))
                        }
                        
                        // POPUP: PISTA INTERMEDIA LOCALIZADA
                        if controlador.pantallas_emergentes.contains(.pistaEncontrada) {
                            PistaEncontradaView(numeroPista: pistaActualDetectada)
                                .frame(height: 320)
                                .background(Color(.systemBackground))
                                .cornerRadius(20)
                                .shadow(radius: 10)
                                .padding()
                                .transition(.move(edge: .bottom))
                        }
                        
                        // POPUP: PANTALLA DE VICTORIA FINAL 🏆
                        if controlador.pantallas_emergentes.contains(.victoria) {
                            PantallaVictoriaView()
                                .frame(height: 400)
                                .background(Color(.systemBackground))
                                .cornerRadius(20)
                                .shadow(radius: 12)
                                .padding()
                                .transition(.move(edge: .bottom))
                        }
                        
                        // 👇 NUEVO POPUP: CHAT EXCLUSIVO CON NPC
                        if controlador.pantallas_emergentes.contains(.chatNPC) {
                            ChatNPCView()
                                .frame(height: 450) // Más alto para que quepa bien el teclado
                                .background(Color(.systemBackground))
                                .cornerRadius(20)
                                .shadow(radius: 12)
                                .padding()
                                .transition(.move(edge: .bottom))
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            VStack(spacing: 12) {
                Divider()
                
                Slider(value: $lejitud, in: 0...5)
                    .onChange(of: lejitud) {
                        controlador.alejar_planetas(lejitud: lejitud)
                    }
                
                HStack(spacing: 20) {
                    Button {
                        controladorChat.cambiarConversacion(a: "npc_biblioteca")

                        controlador.pantallas_emergentes.append(.chatNPC)
                    } label: {
                        Text("Hablar con NPC")
                            .font(.headline)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(Color.purple.opacity(0.2))
                            .foregroundStyle(Color.purple)
                            .cornerRadius(8)
                    }
                    
                    Button {
                        controlador.pantallas_emergentes.append(.cifradoCesar)
                    } label: {
                        Text("Abrir Cifrado César")
                            .font(.headline)
                            .foregroundStyle(Color.blue)
                    }
                }
                
                HStack {
                    ForEach(controlador.historial_comandos) { comando in
                        Text("Comando ejectudado \(comando.carga_util) ")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding([.horizontal, .bottom])
            .background(Color(.systemBackground))
        }
        .ignoresSafeArea(edges: .bottom)
        .onChange(of: gestorGPS.ubicacionActual) { _, nuevaUbicacion in
            guard nuevaUbicacion != nil else { return }
            
            for pista in listaPistas {
                let metros = gestorGPS.distanciaAlObjetivo(latitudDestino: pista.latitud, longitudDestino: pista.longitud)
                
                if metros < 30.0 && !pistasCompletadas.contains(pista.id) {
                    pistasCompletadas.insert(pista.id)
                    pistaActualDetectada = pista.id
                    
                    if pistasCompletadas.count == listaPistas.count {
                        controlador.pantallas_emergentes.append(.victoria)
                    } else {
                        controlador.pantallas_emergentes.append(.pistaEncontrada)
                    }
                }
            }
        }
    }
}

#Preview {
    Inicio()
        .environment(ControladorAplicacion())
        .environment(ControladorChat())
}
