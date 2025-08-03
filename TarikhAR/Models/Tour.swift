//
//  Tour.swift
//  TarikhAR
//
//  Created by Abdulrahman Alshehri on 08/02/1447 AH.
//

import Foundation
import SwiftData

@Model
class Tour: Codable {
    @Attribute(.unique) var id: UUID
    var name: String
    var tourDescription: String
    var region: String
    var coverImageURL: String
    var pointsOfInterest: [PointOfInterest]
    var isPremium: Bool
    var price: Double?
    
    init(id: UUID = UUID(), name: String, description: String, region: String, coverImageURL: String, pointsOfInterest: [PointOfInterest] = [], isPremium: Bool = false, price: Double? = nil) {
        self.id = id
        self.name = name
        self.tourDescription = description
        self.region = region
        self.coverImageURL = coverImageURL
        self.pointsOfInterest = pointsOfInterest
        self.isPremium = isPremium
        self.price = price
    }
    
    // MARK: - Codable
    enum CodingKeys: String, CodingKey {
        case id, name
        case tourDescription = "description"
        case region, coverImageURL, pointsOfInterest, isPremium, price
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.tourDescription = try container.decode(String.self, forKey: .tourDescription)
        self.region = try container.decode(String.self, forKey: .region)
        self.coverImageURL = try container.decode(String.self, forKey: .coverImageURL)
        self.pointsOfInterest = try container.decode([PointOfInterest].self, forKey: .pointsOfInterest)
        self.isPremium = try container.decode(Bool.self, forKey: .isPremium)
        self.price = try container.decodeIfPresent(Double.self, forKey: .price)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(tourDescription, forKey: .tourDescription)
        try container.encode(region, forKey: .region)
        try container.encode(coverImageURL, forKey: .coverImageURL)
        try container.encode(pointsOfInterest, forKey: .pointsOfInterest)
        try container.encode(isPremium, forKey: .isPremium)
        try container.encodeIfPresent(price, forKey: .price)
    }
} 