//
//  ARViewModel.swift
//  TarikhAR
//
//  Created by Abdulrahman Alshehri on 08/02/1447 AH.
//

import Foundation
import SwiftUI
import ARKit
import CoreLocation
import RealityKit

@MainActor
class ARViewModel: NSObject, ObservableObject {
    @Published var currentTour: Tour?
    @Published var nearbyPOIs: [PointOfInterest] = []
    @Published var activePOI: PointOfInterest?
    @Published var isLocationPermissionGranted = false
    @Published var arSessionStatus: String = "Starting..."
    
    private let locationService = LocationService.shared
    private let proximityThreshold: Double = 1000.0 // 1km for easier testing
    
    var arView: RealityKit.ARView?
    private var loadedEntities: [UUID: ModelEntity] = [:]
    
    override init() {
        super.init()
        setupLocationService()
    }
    
    private func setupLocationService() {
        locationService.delegate = self
        
        // Only request permission if not already granted
        if locationService.authorizationStatus == .notDetermined {
            locationService.requestLocationPermission()
        } else if locationService.authorizationStatus == .authorizedWhenInUse || 
                  locationService.authorizationStatus == .authorizedAlways {
            locationService.startLocationUpdates()
            isLocationPermissionGranted = true
        }
    }
    
    func startARSession() {
        guard let arView = arView else { return }
        
        let configuration = ARWorldTrackingConfiguration()
        configuration.planeDetection = [.horizontal, .vertical]
        configuration.environmentTexturing = .automatic
        
        if ARWorldTrackingConfiguration.supportsFrameSemantics(.personSegmentationWithDepth) {
            configuration.frameSemantics.insert(.personSegmentationWithDepth)
        }
        
        arView.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
        arSessionStatus = "AR session started"
    }
    
    func pauseARSession() {
        arView?.session.pause()
        arSessionStatus = "AR session paused"
    }
    
    func setCurrentTour(_ tour: Tour) {
        currentTour = tour
        updateNearbyPOIs()
    }
    
    // For testing: simulate being near a POI
    func simulateProximityTo(_ poi: PointOfInterest) {
        if !nearbyPOIs.contains(where: { $0.id == poi.id }) {
            nearbyPOIs.append(poi)
        }
        loadARContent(for: poi)
    }
    
    // For testing: always load AR content regardless of location
    func loadTestARContent() {
        guard let tour = currentTour else { return }
        
        print("🧪 Loading test AR content for all POIs...")
        
        for (index, poi) in tour.pointsOfInterest.enumerated() {
            // Create content at different positions for testing
            Task {
                let entity = await createProceduralEntity(for: poi)
                
                // Position entities in a horizontal line directly in front of user
                let spacing: Float = 1.5 // 1.5 meters apart
                let startX: Float = -spacing * Float(tour.pointsOfInterest.count - 1) / 2.0
                let position = SIMD3<Float>(
                    startX + Float(index) * spacing,  // Spread horizontally
                    0.0,  // At eye level
                    -2.0  // 2 meters in front
                )
                
                await setupEntityInScene(entity: entity, at: position, for: poi)
                
                print("📍 Positioned \(poi.name) at position \(position) (index \(index))")
            }
        }
        
        nearbyPOIs = tour.pointsOfInterest
    }
    
    // For debugging: force reload all AR content
    func forceReloadARContent() {
        print("🔄 Force reloading AR content...")
        clearAllARContent()
        
        // Wait a moment then reload
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.loadTestARContent()
        }
    }
    
    private func updateNearbyPOIs() {
        guard let tour = currentTour else { return }
        
        // If no location, load all POIs for testing
        guard let currentLocation = locationService.currentLocation else {
            nearbyPOIs = tour.pointsOfInterest
            // Auto-load first POI for testing
            if let firstPOI = tour.pointsOfInterest.first {
                loadARContent(for: firstPOI)
            }
            return
        }
        
        let previousNearbyPOIs = nearbyPOIs
        nearbyPOIs = tour.pointsOfInterest.filter { poi in
            let poiLocation = CLLocation(latitude: poi.latitude, longitude: poi.longitude)
            let distance = currentLocation.distance(from: poiLocation)
            return distance <= proximityThreshold
        }
        
        // Load AR content for new nearby POIs
        for poi in nearbyPOIs {
            if !previousNearbyPOIs.contains(where: { $0.id == poi.id }) {
                loadARContent(for: poi)
            }
        }
        
        // Remove AR content for POIs no longer nearby
        for poi in previousNearbyPOIs {
            if !nearbyPOIs.contains(where: { $0.id == poi.id }) {
                removeARContent(for: poi)
            }
        }
    }
    
    func selectPOI(_ poi: PointOfInterest) {
        activePOI = poi
        loadARContent(for: poi)
    }
    
    private func loadARContent(for poi: PointOfInterest) {
        guard let arContent = poi.arContent,
              arContent.type == .model3D,
              loadedEntities[poi.id] == nil else { return }
        
        Task {
            await loadAndPositionEntity(for: poi, from: arContent.assetURL)
        }
    }
    
    private func loadAndPositionEntity(for poi: PointOfInterest, from urlString: String) async {
        do {
            // Create procedural 3D content instead of loading from URL
            let entity = await createProceduralEntity(for: poi)
            
            let position = calculateEntityPosition(for: poi)
            await setupEntityInScene(entity: entity, at: position, for: poi)
            
        } catch {
            print("Failed to load AR content: \(error)")
        }
    }
    
    @MainActor
    private func createProceduralEntity(for poi: PointOfInterest) async -> ModelEntity {
        // Create different 3D shapes and colors based on POI type for visual variety
        let mesh: MeshResource
        let material: SimpleMaterial
        
        switch poi.name {
        case let name where name.contains("Fortress") || name.contains("Citadel"):
            // Create a large castle-like structure for fortresses
            mesh = .generateBox(width: 1.0, height: 1.2, depth: 1.0)
            material = SimpleMaterial(color: .red, roughness: 0.1, isMetallic: false)
        case let name where name.contains("Bazaar") || name.contains("Souq") || name.contains("Market"):
            // Create a wide, shorter structure for markets
            mesh = .generateBox(width: 1.2, height: 0.6, depth: 1.6)
            material = SimpleMaterial(color: .green, roughness: 0.1, isMetallic: false)
        case let name where name.contains("Palace") || name.contains("Mosque"):
            // Create a large dome-like structure for palaces and mosques
            mesh = .generateSphere(radius: 0.6)
            material = SimpleMaterial(color: .purple, roughness: 0.1, isMetallic: false)
        default:
            // Default to a simple monument obelisk
            mesh = .generateBox(width: 0.4, height: 1.6, depth: 0.4)
            material = SimpleMaterial(color: .orange, roughness: 0.1, isMetallic: false)
        }
        
        let entity = ModelEntity(mesh: mesh, materials: [material])
        
        // Add some visual flair with a floating animation
        let rotationAnimation = FromToByAnimation<Transform>(
            name: "rotation",
            from: .init(scale: .one, rotation: simd_quatf(), translation: .zero),
            to: .init(scale: .one, rotation: simd_quatf(angle: .pi * 2, axis: [0, 1, 0]), translation: .zero),
            duration: 8.0,
            timing: .linear,
            bindTarget: .transform
        )
        
        let animationResource = try! AnimationResource.generate(with: rotationAnimation)
        entity.playAnimation(animationResource.repeat())
        
        // Add a text label above the 3D model
        await addTextLabel(to: entity, text: poi.name)
        
        print("🎨 Created \(poi.name): \(String(describing: type(of: mesh))) with \(material.color) color")
        
        return entity
    }
    
    @MainActor
    private func addTextLabel(to entity: ModelEntity, text: String) async {
        // Create a simple text billboard that always faces the camera
        let textMesh = MeshResource.generateText(
            text,
            extrusionDepth: 0.02,
            font: .systemFont(ofSize: 0.1),
            containerFrame: .zero,
            alignment: .center,
            lineBreakMode: .byWordWrapping
        )
        
        let textMaterial = SimpleMaterial(color: .white, isMetallic: false)
        let textEntity = ModelEntity(mesh: textMesh, materials: [textMaterial])
        
        // Position text above the main entity
        textEntity.position = [0, 0.5, 0]
        textEntity.scale = [1.0, 1.0, 1.0]
        
        entity.addChild(textEntity)
        
        print("📝 Added text label '\(text)' above the model")
    }
    
    private func calculateEntityPosition(for poi: PointOfInterest) -> SIMD3<Float> {
        let userLocation = locationService.currentLocation?.coordinate ?? CLLocationCoordinate2D(latitude: 0, longitude: 0)
        
        // Calculate relative position (simplified positioning)
        let deltaLat = poi.latitude - userLocation.latitude
        let deltaLon = poi.longitude - userLocation.longitude
        
        // Convert to meters (approximate)
        let xPos = Float(deltaLon * 111320 * cos(userLocation.latitude * .pi / 180))
        let zPos = Float(-deltaLat * 111320) // Negative Z for forward
        
        return SIMD3<Float>(xPos, 0, zPos)
    }
    
    @MainActor
    private func setupEntityInScene(entity: ModelEntity, at position: SIMD3<Float>, for poi: PointOfInterest) {
        // Create a world anchor at the specified position
        let anchor = AnchorEntity(world: position)
        anchor.addChild(entity)
        
        // Make sure the entity is at the origin relative to its anchor
        entity.position = SIMD3<Float>(0, 0, 0)
        entity.scale = SIMD3<Float>(1.0, 1.0, 1.0)
        
        // Add the anchor to the scene
        arView?.scene.addAnchor(anchor)
        
        // Store the entity for management
        loadedEntities[poi.id] = entity
        activePOI = poi
        
        print("✅ AR content loaded for: \(poi.name) at world position: \(position)")
        print("📦 Entity local position: \(entity.position), scale: \(entity.scale)")
        print("⚓ Anchor world transform: \(anchor.transform)")
        print("🎯 Total anchors in scene: \(arView?.scene.anchors.count ?? 0)")
    }
    
    private func removeARContent(for poi: PointOfInterest) {
        if let entity = loadedEntities[poi.id] {
            // Remove the anchor that contains this entity
            if let anchor = entity.parent as? AnchorEntity {
                arView?.scene.removeAnchor(anchor)
            } else {
                entity.removeFromParent()
            }
            loadedEntities.removeValue(forKey: poi.id)
            
            if activePOI?.id == poi.id {
                activePOI = nil
            }
            
            print("🗑️ AR content removed for: \(poi.name)")
        }
    }
    
    private func clearAllARContent() {
        for (poiId, entity) in loadedEntities {
            if let anchor = entity.parent as? AnchorEntity {
                arView?.scene.removeAnchor(anchor)
            } else {
                entity.removeFromParent()
            }
        }
        loadedEntities.removeAll()
        activePOI = nil
        print("🧹 All AR content cleared")
    }
}

// MARK: - LocationServiceDelegate
extension ARViewModel: LocationServiceDelegate {
    nonisolated func locationService(_ service: LocationService, didUpdateLocation location: CLLocation) {
        Task { @MainActor in
            updateNearbyPOIs()
        }
    }
    
    nonisolated func locationService(_ service: LocationService, didChangeAuthorizationStatus status: CLAuthorizationStatus) {
        Task { @MainActor in
            isLocationPermissionGranted = (status == .authorizedWhenInUse || status == .authorizedAlways)
        }
    }
    
    nonisolated func locationService(_ service: LocationService, didFailWithError error: Error) {
        Task { @MainActor in
            print("Location service failed: \(error)")
        }
    }
} 