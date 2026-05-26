//
//  mensaje.swift
//  Shimeji
//
//  Created by Jadzia Galletas on 04/05/26.
//
import Foundation

struct Mensaje: Identifiable, Codable {
    var id: String
    var texto: String
    var remitente: String
    var timestamp: Date
    
    // Este inicializador permite crear un mensaje usando "rol" y "contenido"
    // pero los guarda en tus variables originales "remitente" y "texto"
    init(rol: String, contenido: String) {
        self.id = UUID().uuidString
        self.texto = contenido
        self.remitente = rol
        self.timestamp = Date()
    }
}
