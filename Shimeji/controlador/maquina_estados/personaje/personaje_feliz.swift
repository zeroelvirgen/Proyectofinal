//
//  personaje_feliz.swift
//  Shimeji
//
//  Created by Jadzia Galletas on 11/05/26.
//

class PersonajeFeliz: Estado {
    var contexto: (any MaquinaEstadosGenerica)? = nil
    
    var descripcion: String = "Está feliz como Caillou, compórtate de forma alegre, entusiasta y usa expresiones animadas."
    
    // Ahora conoce todas las emociones a las que puede cambiar
    var posibles_estados: [String] = [
        PersonajeNeutro.nombre,
        PersonajeEnojado.nombre,
        PersonajeTriste.nombre
    ]
    
    static var nombre: String = "PersonajeEnEstadoFeliz"
    
    func inicializar() {
        print("El personaje ahora está Feliz. ¡A celebrar!")
    }
    
    func actualizar(_ tipo_interaccion: TiposDeInteraccion, _ interaccion: BotonesDisponibles) { }
    
    func finalizar() {
        print("El personaje deja de estar Feliz.")
    }
    
    // Lógica para procesar el cambio de humor enviado por la IA
    func reaccion(estimulo: String) {
        if posibles_estados.contains(estimulo) {
            contexto?.realizar_cambio_de_estado(a: estimulo)
        }
    }
}
