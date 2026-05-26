//
//  personaje_triste.swift
//  Shimeji
//
//  Created by Jadzia Galletas on 25/05/26.
//

class PersonajeTriste: Estado {
    var contexto: (any MaquinaEstadosGenerica)? = nil
    
    var descripcion: String = "Se siente decaído, melancólico y con la energía baja. Responde con desánimo, suspiros y respuestas que reflejen tristeza profunda."
    
    var posibles_estados: [String] = [
        PersonajeNeutro.nombre,
        PersonajeFeliz.nombre,
        PersonajeEnojado.nombre
    ]
    
    static var nombre: String = "PersonajeEnEstadoTriste"
    
    func inicializar() {
        print("El personaje se ha puesto triste. Necesita apoyo.")
    }
    
    func actualizar(_ tipo_interaccion: TiposDeInteraccion, _ interaccion: BotonesDisponibles) { }
    
    func finalizar() {
        print("El personaje deja atrás la tristeza.")
    }
    
    func reaccion(estimulo: String) {
        if posibles_estados.contains(estimulo) {
            contexto?.realizar_cambio_de_estado(a: estimulo)
        }
    }
}
