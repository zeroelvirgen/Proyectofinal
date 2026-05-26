//
//  personaje_neutro.swift
//  Shimeji
//
//  Created by Jadzia Galletas on 11/05/26.
//
import SwiftUI
import mundo_virtual

class personaje_neutro: Estado {
    var contexto: (any MaquinaEstadosGenerica)? = nil
    
    var descripcion: String = "Nuestro queridisimo personaje se comporta de forma neutra como cualqueir otra persona sobre la faz de la tierra"
    
    // Sabe que desde aquí solo puede pasar a estar Feliz
    var posibles_estados: [String] = [PersonajeFeliz.nombre]
    
    static var nombre: String = "PersonajeEnEstadoNeutro"
    
    func inicializar() {
        print("El personaje ahora está Neutro.")
    }
    
    func actualizar(_ tipo_interaccion: TiposDeInteraccion, _ interaccion: BotonesDisponibles) {
        
    }
    
    func finalizar() {
        print("El personaje deja de estar Neutro.")
    }
    
    // 👇 Esta es la lógica corregida. Las llaves SÍ van aquí porque es una clase.
    func reaccion(estimulo: String) {
        if estimulo == PersonajeFeliz.nombre {
            contexto?.realizar_cambio_de_estado(a: PersonajeFeliz.nombre)
        }
    }
}
