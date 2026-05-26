//
//  gestor_gps.swift
//  Shimeji
//
//  Created by alumno on 5/20/26.
//

import Foundation
import CoreLocation
import Observation

@Observable
class GestorGPS: NSObject, CLLocationManagerDelegate {
    private var locationManager = CLLocationManager()
    
    public var ubicacionActual: CLLocation?
    public var permisoConcedido: Bool = false
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let ubicacion = locations.last {
            self.ubicacionActual = ubicacion
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            permisoConcedido = true
        } else {
            permisoConcedido = false
        }
    }
    

    func distanciaAlObjetivo(latitudDestino: Double, longitudDestino: Double) -> Double {
            guard let actual = ubicacionActual else { return 9999.0 }
            
            // Esta es la línea que faltaba para crear el punto en el mapa
            let destino = CLLocation(latitude: latitudDestino, longitude: longitudDestino)

            return actual.distance(from: destino)
        }
}
