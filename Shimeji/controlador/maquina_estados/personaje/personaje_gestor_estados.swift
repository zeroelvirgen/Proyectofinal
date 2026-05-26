//
//  personaje_gestor_estados.swift
//  Shimeji
//
//  Created by Jadzia Galletas on 11/05/26.
//

class PersonajeGestorEstados: MaquinaEstadosGenerica {
    var controlador_general: (any ProcesarComandos)?
    
    var contexto: (any MaquinaEstadosGenerica)?
    
    var descripcion: String = "Esta no la vamos a tomar en cuenta"
    
    var posibles_estados: [String] = []
    
    static var nombre: String = "Gestor de estados basico"
    
    var estados_disponibles: [String: Estado] = [
        PersonajeNeutro.nombre: PersonajeNeutro(),
        PersonajeFeliz.nombre: PersonajeFeliz(),
        PersonajeEnojado.nombre: PersonajeEnojado(), // Asegúrate de tenerlos aquí
        PersonajeTriste.nombre: PersonajeTriste()
    ]
    
    var estado_actual: Estado? = nil
    var nombre_estado_actual: String?
    
    init(){
        realizar_cambio_de_estado(a: PersonajeNeutro.nombre)
        estado_actual?.contexto = self
    }
    
    // 👇 ESTA ES LA FUNCIÓN QUE SOLUCIONA EL ERROR EN CONTROLADORCHAT
    func recibir_comando_ia(nuevo_estado: String) {
        // Verificamos si el nuevo estado existe en nuestros registros
        if estados_disponibles.keys.contains(nuevo_estado) {
            print("IA ordenando cambio a: \(nuevo_estado)")
            self.realizar_cambio_de_estado(a: nuevo_estado)
        } else {
            print("Error: La IA intentó cambiar a un estado inexistente: \(nuevo_estado)")
        }
    }
    
    func generar_contexto_textual() -> Contexto {
        let contexto_actual = Contexto(
            historia: "Aqui colocamos la historia de nuestro personaje",
            personalidad: "Aqui colocamos la personalidad de nuestro agente ",
            estados_disponibles: estado_actual!.posibles_estados,
            estado_actual: nombre_estado_actual!,
            descripcion: estado_actual!.descripcion
        )
        
        return contexto_actual
    }

    func inicializar() { }
    
    func actualizar(_ tipo_interaccion: TiposDeInteraccion, _ interaccion: BotonesDisponibles) {
        estado_actual?.actualizar(tipo_interaccion, interaccion)
    }
    
    func finalizar() { }
    
    func reaccion(estimulo: String) { }
    
    func realizar_cambio_de_estado(a nombre_del_estado_nuevo: String) {
        guard var estado_nuevo = estados_disponibles[nombre_del_estado_nuevo] else {
            fatalError("Parece que el estado \(nombre_del_estado_nuevo) no esta disponible o registrado.")
        }
        
        nombre_estado_actual = nombre_del_estado_nuevo
        
        estado_actual?.finalizar()
        
        estado_nuevo.contexto = self as MaquinaEstadosGenerica
        estado_nuevo.inicializar()
        
        estado_actual = estado_nuevo
    }
}
