//
//  NetworkService.swift
//  TarikhAR
//
//  Created by Abdulrahman Alshehri on 08/02/1447 AH.
//

import Foundation

class NetworkService {
    static let shared = NetworkService()
    
    private init() {}
    
    enum NetworkError: Error, LocalizedError {
        case invalidURL
        case noData
        case decodingError
        case networkError(Error)
        
        var errorDescription: String? {
            switch self {
            case .invalidURL:
                return "Invalid URL"
            case .noData:
                return "No data received"
            case .decodingError:
                return "Failed to decode data"
            case .networkError(let error):
                return error.localizedDescription
            }
        }
    }
    
    func fetchTours() async throws -> [Tour] {
        // Return mock data for development
        return getMockTours()
    }
    
    func downloadARAsset(from url: String) async throws -> Data {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        
        // For mock data, return empty data
        // In real implementation, this would download the actual .usdz file
        return Data()
    }
    
    private func getMockTours() -> [Tour] {
        return [
            createRiyadhHistoricalTour(),
            createCairoHistoricalTour(),
            createIstanbulHistoricalTour(),
            createMeccaHistoricalTour()
        ]
    }
    
    private func createRiyadhHistoricalTour() -> Tour {
        let masmakFortress = PointOfInterest(
            name: "Masmak Fortress",
            description: "Historic fortress built in 1865, where King Abdulaziz captured Riyadh in 1902, marking the beginning of modern Saudi Arabia.",
            latitude: 24.6308,
            longitude: 46.7127,
            arContent: ARContent(
                type: .model3D,
                assetURL: "https://developer.apple.com/augmented-reality/quick-look/models/chairside/chair_swan.usdz"
            )
        )
        
        let deerahSouq = PointOfInterest(
            name: "Deerah Souq",
            description: "Traditional market that has been the heart of Riyadh's commerce for over 150 years.",
            latitude: 24.6297,
            longitude: 46.7140,
            arContent: ARContent(
                type: .model3D,
                assetURL: "https://developer.apple.com/augmented-reality/quick-look/models/cupandsaucer/CupAndSaucer.usdz"
            )
        )
        
        let mutmainnaPalace = PointOfInterest(
            name: "Murabba Palace",
            description: "Former royal palace of King Abdulaziz, built in 1938, showcasing traditional Najdi architecture.",
            latitude: 24.6508,
            longitude: 46.7047,
            arContent: ARContent(
                type: .model3D,
                assetURL: "https://developer.apple.com/augmented-reality/quick-look/models/drummertoy/DrummerToy.usdz"
            )
        )
        
        return Tour(
            name: "Historic Riyadh",
            description: "Explore the historical heart of Saudi Arabia's capital, from ancient fortresses to traditional markets.",
            region: "Riyadh, Saudi Arabia",
            coverImageURL: "https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=800",
            pointsOfInterest: [masmakFortress, deerahSouq, mutmainnaPalace],
            isPremium: false,
            price: nil
        )
    }
    
    private func createCairoHistoricalTour() -> Tour {
        let citadel = PointOfInterest(
            name: "Citadel of Saladin",
            description: "Medieval Islamic fortification built by Saladin in 1176 to protect Cairo from Crusader attacks.",
            latitude: 30.0291,
            longitude: 31.2601,
            arContent: ARContent(
                type: .model3D,
                assetURL: "https://developer.apple.com/augmented-reality/quick-look/models/gramophone/gramophone.usdz"
            )
        )
        
        let khanElKhalili = PointOfInterest(
            name: "Khan El-Khalili Bazaar",
            description: "Famous bazaar dating back to the 14th century, a center of trade and craftsmanship.",
            latitude: 30.0482,
            longitude: 31.2624,
            arContent: ARContent(
                type: .model3D,
                assetURL: "https://developer.apple.com/augmented-reality/quick-look/models/teapot/teapot.usdz"
            )
        )
        
        return Tour(
            name: "Medieval Cairo",
            description: "Journey through Islamic Cairo's medieval streets, exploring mosques, bazaars, and ancient fortifications.",
            region: "Cairo, Egypt",
            coverImageURL: "https://images.unsplash.com/photo-1535479172910-8bb5d2b3f2b0?w=800",
            pointsOfInterest: [citadel, khanElKhalili],
            isPremium: true,
            price: 4.99
        )
    }
    
    private func createIstanbulHistoricalTour() -> Tour {
        let hagiaSophia = PointOfInterest(
            name: "Hagia Sophia",
            description: "Architectural marvel built in 537 AD, served as cathedral, mosque, and museum.",
            latitude: 41.0086,
            longitude: 28.9802,
            arContent: ARContent(
                type: .model3D,
                assetURL: "https://developer.apple.com/augmented-reality/quick-look/models/wheelbarrow/wheelbarrow.usdz"
            )
        )
        
        let grandBazaar = PointOfInterest(
            name: "Grand Bazaar",
            description: "One of the oldest covered markets in the world, built in 1461 with 4,000 shops.",
            latitude: 41.0109,
            longitude: 28.9683,
            arContent: ARContent(
                type: .model3D,
                assetURL: "https://developer.apple.com/augmented-reality/quick-look/models/pancakes/pancakes.usdz"
            )
        )
        
        return Tour(
            name: "Byzantine Istanbul",
            description: "Discover the layers of history in Istanbul, from Byzantine churches to Ottoman bazaars.",
            region: "Istanbul, Turkey",
            coverImageURL: "https://images.unsplash.com/photo-1524231757912-21f4fe3a7200?w=800",
            pointsOfInterest: [hagiaSophia, grandBazaar],
            isPremium: true,
            price: 6.99
        )
    }
    
    private func createMeccaHistoricalTour() -> Tour {
        let masjidalHaram = PointOfInterest(
            name: "Masjid al-Haram Historic View",
            description: "Historical perspective of the Grand Mosque expansion through the ages.",
            latitude: 21.4225,
            longitude: 39.8262,
            arContent: ARContent(
                type: .model3D,
                assetURL: "https://developer.apple.com/augmented-reality/quick-look/models/vintagerobotb/vintagerobotb9.usdz"
            )
        )
        
        return Tour(
            name: "Historical Mecca",
            description: "Explore the historical development of the holiest city in Islam through AR reconstructions.",
            region: "Mecca, Saudi Arabia",
            coverImageURL: "https://images.unsplash.com/photo-1565552645632-d725f39d4eef?w=800",
            pointsOfInterest: [masjidalHaram],
            isPremium: true,
            price: 9.99
        )
    }
} 