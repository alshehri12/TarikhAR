//
//  ARView.swift
//  TarikhAR
//
//  Created by Abdulrahman Alshehri on 08/02/1447 AH.
//

import SwiftUI
import ARKit
import RealityKit

struct ARView: View {
    let tour: Tour
    @StateObject private var arViewModel = ARViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showingPOIDetails = false
    
    var body: some View {
        ZStack {
            // AR Camera View
            ARViewContainer(arViewModel: arViewModel)
                .ignoresSafeArea()
            
            // UI Overlay
            VStack {
                // Top Bar
                topBar
                
                Spacer()
                
                // Bottom UI
                bottomUI
                
                // Debug button for reloading content
                HStack {
                    Spacer()
                    Button("🔄 Reload AR") {
                        arViewModel.forceReloadARContent()
                    }
                    .padding()
                    .background(Color.blue.opacity(0.8))
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    .padding(.trailing)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            arViewModel.setCurrentTour(tour)
            arViewModel.startARSession()
            
            // Load test AR content for immediate visualization
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                arViewModel.loadTestARContent()
            }
        }
        .onDisappear {
            arViewModel.pauseARSession()
        }
        .sheet(isPresented: $showingPOIDetails) {
            if let activePOI = arViewModel.activePOI {
                POIDetailSheet(poi: activePOI)
            }
        }
    }
    
    private var topBar: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.white)
                    .background(Color.black.opacity(0.3))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text(tour.name)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text(arViewModel.arSessionStatus)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding()
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.black.opacity(0.3), Color.clear]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    private var bottomUI: some View {
        VStack(spacing: 16) {
            // Location Status
            if !arViewModel.isLocationPermissionGranted {
                locationPermissionBanner
            }
            
            // Active POI Info
            if let activePOI = arViewModel.activePOI {
                activePOICard(activePOI)
            }
            
            // Nearby POIs List
            if !arViewModel.nearbyPOIs.isEmpty {
                nearbyPOIsList
            } else {
                noContentMessage
            }
        }
        .padding()
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.clear, Color.black.opacity(0.3)]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    private var locationPermissionBanner: some View {
        VStack {
            Image(systemName: "location.slash")
                .font(.title2)
                .foregroundColor(.orange)
            
            Text("Location permission required for AR features")
                .font(.caption)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color.orange.opacity(0.2))
        .cornerRadius(12)
    }
    
    private func activePOICard(_ poi: PointOfInterest) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "location.fill")
                    .foregroundColor(.blue)
                
                Text(poi.name)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("Details") {
                    showingPOIDetails = true
                }
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
            
            if !poi.pointDescription.isEmpty {
                Text(poi.pointDescription)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(2)
            }
        }
        .padding()
        .background(Color.black.opacity(0.6))
        .cornerRadius(12)
    }
    
    private var nearbyPOIsList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Nearby Points of Interest")
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(arViewModel.nearbyPOIs, id: \.id) { poi in
                        Button(action: {
                            arViewModel.selectPOI(poi)
                        }) {
                            VStack {
                                Image(systemName: poi.id == arViewModel.activePOI?.id ? "location.fill" : "location")
                                    .font(.title3)
                                    .foregroundColor(poi.id == arViewModel.activePOI?.id ? .blue : .white)
                                
                                Text(poi.name)
                                    .font(.caption2)
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                            }
                            .padding(8)
                            .background(Color.black.opacity(0.6))
                            .cornerRadius(8)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    private var noContentMessage: some View {
        VStack {
            Image(systemName: "location.magnifyingglass")
                .font(.title2)
                .foregroundColor(.white.opacity(0.6))
            
            Text("Move closer to points of interest to see AR content")
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

// MARK: - ARViewContainer
struct ARViewContainer: UIViewRepresentable {
    let arViewModel: ARViewModel
    
    func makeUIView(context: Context) -> RealityKit.ARView {
        let arView = RealityKit.ARView(frame: .zero)
        arViewModel.arView = arView
        return arView
    }
    
    func updateUIView(_ uiView: RealityKit.ARView, context: Context) {
        // Update the view if needed
    }
}

// MARK: - POI Detail Sheet
struct POIDetailSheet: View {
    let poi: PointOfInterest
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // POI Name and Location
                    VStack(alignment: .leading, spacing: 8) {
                        Text(poi.name)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        HStack {
                            Image(systemName: "location.fill")
                                .foregroundColor(.blue)
                            
                            Text("Latitude: \(poi.latitude, specifier: "%.6f")")
                            Text("Longitude: \(poi.longitude, specifier: "%.6f")")
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                    }
                    
                    Divider()
                    
                    // Description
                    if !poi.pointDescription.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description")
                                .font(.headline)
                            
                            Text(poi.pointDescription)
                                .font(.body)
                        }
                    }
                    
                    // AR Content Info
                    if let arContent = poi.arContent {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("AR Content")
                                .font(.headline)
                            
                            HStack {
                                Image(systemName: iconForARContentType(arContent.type))
                                    .foregroundColor(.blue)
                                
                                Text(arContent.type.rawValue.capitalized)
                                    .font(.body)
                            }
                        }
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Point of Interest")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func iconForARContentType(_ type: ARContentType) -> String {
        switch type {
        case .model3D:
            return "cube"
        case .video:
            return "play.rectangle"
        case .audio:
            return "speaker.wave.2"
        }
    }
}

#Preview {
    ARView(tour: Tour(
        name: "Sample Tour",
        description: "A sample tour for preview",
        region: "Sample Region",
        coverImageURL: "",
        pointsOfInterest: []
    ))
} 