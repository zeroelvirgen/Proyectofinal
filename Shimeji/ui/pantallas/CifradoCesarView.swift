//
//  CifradoCesarView.swift
//  Shimeji
//
//  Created by alumno on 5/18/26.
//

import SwiftUI

struct CifradoCesarView: View {
    @Environment(ControladorAplicacion.self) var controlador
    
    @State private var textoEntrada: String = ""
    @State private var desplazamiento: Int = 0
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text("Descifrador Cesar")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                
                Button(action: {
                    controlador.pantallas_emergentes.removeAll { $0 == .cifradoCesar }
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title)
                        .foregroundColor(.gray)
                }
            }
            .padding(.horizontal)
            .padding(.top)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Texto a descifrar:")
                    .font(.headline)
                    .foregroundColor(.gray)
                
                TextField("Escribe o pega el codigo aqui...", text: $textoEntrada)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocapitalization(.allCharacters)
                    .disableAutocorrection(true)
            }
            .padding(.horizontal)
            
         
            VStack(spacing: 10) {
                Text("Ajuste de Desplazamiento")
                    .font(.headline)
                
                Stepper("Posiciones: \(desplazamiento)", value: $desplazamiento, in: 0...25)
                    .padding(.horizontal)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(8)
            }
            .padding(.horizontal)
            
      
            VStack(alignment: .leading, spacing: 8) {
                Text("Resultado del escaneo:")
                    .font(.headline)
                    .foregroundColor(.gray)
                
                Text(descifrarTexto(textoEntrada, con: desplazamiento))
                    .font(.system(.title3, design: .monospaced))
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .frame(minHeight: 100, alignment: .topLeading)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(10)
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .padding(.vertical)
    }
    

    private func descifrarTexto(_ texto: String, con shift: Int) -> String {
        let desplazamientoReal = (26 - shift) % 26
        
        return texto.uppercased().map { caracter -> String in
            guard let ascii = caracter.asciiValue else { return String(caracter) }
            
            if ascii >= 65 && ascii <= 90 {
                let base = 65
                let nuevaPosicion = (Int(ascii) - base + desplazamientoReal) % 26
                if let escalar = UnicodeScalar(base + nuevaPosicion) {
                    return String(escalar)
                }
            }
            return String(caracter)
        }.joined()
    }
}

#Preview {
    CifradoCesarView()
        .environment(ControladorAplicacion())
}
