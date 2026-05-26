//
//  personaje_enojado.swift
//  Shimeji
//
//  Created by Jadzia Galletas on 25/05/26.
//

class PersonajeEnojado: Estado {
    var contexto: (any MaquinaEstadosGenerica)? = nil
    
    var descripcion: String = "Está sumamente molesto y de mal humor. Responde de forma cortante, usa exclamaciones de frustración y muestra descontento con el usuario."
    
    var posibles_estados: [String] = [
        PersonajeNeutro.nombre,
        PersonajeFeliz.nombre,
        PersonajeTriste.nombre
    ]
    
    static var nombre: String = "PersonajeEnEstadoEnojado"
    
    func inicializar() {
        print("El personaje se ha enojado. Ten cuidado.")
    }
    
    func actualizar(_ tipo_interaccion: TiposDeInteraccion, _ interaccion: BotonesDisponibles) { }
    
    func finalizar() {
        print("El personaje se ha calmado y deja el estado Enojado.")
    }
    
    func reaccion(estimulo: String) {
        if posibles_estados.contains(estimulo) {
            contexto?.realizar_cambio_de_estado(a: estimulo)
        }
    }
}
