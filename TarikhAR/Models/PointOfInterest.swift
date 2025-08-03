//
//  PointOfInterest.swift
//  TarikhAR
//
//  Created by Abdulrahman Alshehri on 08/02/1447 AH.
//

import Foundation
import SwiftData
import CoreLocation

@Model
class PointOfInterest: Codable {
    @Attribute(.unique) var id: UUID
    var name: String
    var pointDescription: String
    var latitude: Double
    var longitude: Double
    var arContent: ARContent?
    
    init(id: UUID = UUID(), name: String, description: String, latitude: Double, longitude: Double, arContent: ARContent? = nil) {
        self.id = id
        self.name = name
        self.pointDescription = description
        self.latitude = latitude
        self.longitude = longitude
        self.arContent = arContent
    }
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
    
    // MARK: - Codable
    enum CodingKeys: String, CodingKey {
        case id, name
        case pointDescription = "description"
        case latitude, longitude, arContent
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.pointDescription = try container.decode(String.self, forKey: .pointDescription)
        self.latitude = try container.decode(Double.self, forKey: .latitude)
        self.longitude = try container.decode(Double.self, forKey: .longitude)
        self.arContent = try container.decodeIfPresent(ARContent.self, forKey: .arContent)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(pointDescription, forKey: .pointDescription)
        try container.encode(latitude, forKey: .latitude)
        try container.encode(longitude, forKey: .longitude)
        try container.encodeIfPresent(arContent, forKey: .arContent)
    }
} 