//
//  ARContent.swift
//  TarikhAR
//
//  Created by Abdulrahman Alshehri on 08/02/1447 AH.
//

import Foundation
import SwiftData

@Model
class ARContent: Codable {
    @Attribute(.unique) var id: UUID
    var type: ARContentType
    var assetURL: String
    
    init(id: UUID = UUID(), type: ARContentType, assetURL: String) {
        self.id = id
        self.type = type
        self.assetURL = assetURL
    }
    
    // MARK: - Codable
    enum CodingKeys: String, CodingKey {
        case id, type, assetURL
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.type = try container.decode(ARContentType.self, forKey: .type)
        self.assetURL = try container.decode(String.self, forKey: .assetURL)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(type, forKey: .type)
        try container.encode(assetURL, forKey: .assetURL)
    }
}

enum ARContentType: String, Codable, CaseIterable {
    case model3D = "model3D"
    case video = "video"
    case audio = "audio"
} 