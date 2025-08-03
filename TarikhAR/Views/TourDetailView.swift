//
//  TourDetailView.swift
//  TarikhAR
//
//  Created by Abdulrahman Alshehri on 08/02/1447 AH.
//

import SwiftUI

struct TourDetailView: View {
    let tour: Tour
    @StateObject private var storeKitManager = StoreKitManager.shared
    @StateObject private var persistenceService = PersistenceService.shared
    @State private var showingPurchaseFlow = false
    @State private var canAccessContent = false
    @State private var isLoading = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Cover Image
                coverImageSection
                
                // Tour Info
                tourInfoSection
                
                // Points of Interest
                poisSection
                
                // Start Tour Button
                startTourButton
            }
            .padding()
        }
        .navigationTitle(tour.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                offlineButton
            }
        }
        .task {
            await checkAccessPermissions()
        }
    }
    
    private var coverImageSection: some View {
        AsyncImage(url: URL(string: tour.coverImageURL)) { image in
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
        } placeholder: {
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .overlay(
                    Image(systemName: "photo")
                        .font(.largeTitle)
                        .foregroundColor(.gray)
                )
        }
        .frame(height: 200)
        .cornerRadius(12)
        .clipped()
    }
    
    private var tourInfoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(tour.name)
                    .font(.title)
                    .fontWeight(.bold)
                
                Spacer()
                
                if tour.isPremium {
                    HStack {
                        Image(systemName: "crown.fill")
                            .foregroundColor(.orange)
                        Text("Premium")
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.orange.opacity(0.2))
                    .cornerRadius(8)
                }
            }
            
            Text(tour.region)
                .font(.title2)
                .foregroundColor(.secondary)
            
            Text(tour.tourDescription)
                .font(.body)
                .lineSpacing(4)
            
            if let price = tour.price {
                HStack {
                    Text("Price:")
                        .font(.headline)
                    Text("$\(price, specifier: "%.2f")")
                        .font(.headline)
                        .foregroundColor(.accentColor)
                }
            }
        }
    }
    
    private var poisSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Points of Interest (\(tour.pointsOfInterest.count))")
                .font(.title2)
                .fontWeight(.bold)
            
            ForEach(tour.pointsOfInterest, id: \.id) { poi in
                POIRowView(poi: poi)
            }
        }
    }
    
    private var startTourButton: some View {
        VStack(spacing: 12) {
            if tour.isPremium && !canAccessContent {
                Button(action: {
                    showingPurchaseFlow = true
                }) {
                    HStack {
                        Image(systemName: "crown.fill")
                        if let price = tour.price {
                            Text("Purchase Tour - $\(price, specifier: "%.2f")")
                        } else {
                            Text("Purchase Premium Access")
                        }
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .cornerRadius(12)
                }
                .sheet(isPresented: $showingPurchaseFlow) {
                    PurchaseView(tour: tour) {
                        Task {
                            await checkAccessPermissions()
                        }
                    }
                }
            } else {
                NavigationLink(destination: ARView(tour: tour)) {
                    HStack {
                        Image(systemName: "camera.viewfinder")
                        Text("Start AR Tour")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .cornerRadius(12)
                }
                .disabled(isLoading)
            }
        }
    }
    
    private var offlineButton: some View {
        Button(action: {
            persistenceService.saveTour(tour)
        }) {
            Image(systemName: persistenceService.isTourSavedOffline(tour) ? "arrow.down.circle.fill" : "arrow.down.circle")
        }
    }
    
    private func checkAccessPermissions() async {
        isLoading = true
        if tour.isPremium {
            canAccessContent = await storeKitManager.canAccessPremiumContent()
        } else {
            canAccessContent = true
        }
        isLoading = false
    }
}

struct POIRowView: View {
    let poi: PointOfInterest
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(poi.name)
                    .font(.headline)
                
                Text(poi.pointDescription)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                if let arContent = poi.arContent {
                    HStack {
                        Image(systemName: arContentIcon(for: arContent.type))
                            .foregroundColor(.accentColor)
                        Text(arContent.type.rawValue.capitalized)
                            .font(.caption)
                            .foregroundColor(.accentColor)
                    }
                }
            }
            
            Spacer()
            
            VStack {
                Image(systemName: "location.fill")
                    .foregroundColor(.secondary)
                Text("\(poi.latitude, specifier: "%.4f"), \(poi.longitude, specifier: "%.4f")")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
    
    private func arContentIcon(for type: ARContentType) -> String {
        switch type {
        case .model3D:
            return "cube.fill"
        case .video:
            return "play.rectangle.fill"
        case .audio:
            return "speaker.wave.2.fill"
        }
    }
}

struct PurchaseView: View {
    let tour: Tour
    let onPurchaseComplete: () -> Void
    @StateObject private var storeKitManager = StoreKitManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var isPurchasing = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                VStack(spacing: 12) {
                    Image(systemName: "crown.fill")
                        .font(.largeTitle)
                        .foregroundColor(.orange)
                    
                    Text("Premium Tour")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Unlock exclusive AR content and detailed historical information for \(tour.name)")
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                }
                .padding()
                
                if let price = tour.price {
                    VStack(spacing: 16) {
                        Button(action: purchaseTour) {
                            HStack {
                                if isPurchasing {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                } else {
                                    Image(systemName: "crown.fill")
                                }
                                Text("Purchase for $\(price, specifier: "%.2f")")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange)
                            .cornerRadius(12)
                        }
                        .disabled(isPurchasing)
                        
                        Text("or")
                            .foregroundColor(.secondary)
                        
                        Button("Subscribe to TarikhAR Pass") {
                            // Handle subscription
                        }
                        .font(.headline)
                        .foregroundColor(.accentColor)
                    }
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Premium Access")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func purchaseTour() {
        // Implement purchase logic
        isPurchasing = true
        
        // Simulate purchase
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isPurchasing = false
            onPurchaseComplete()
            dismiss()
        }
    }
}

#Preview {
    NavigationView {
        TourDetailView(tour: Tour(
            name: "Historic Riyadh",
            description: "Explore the ancient heart of Saudi Arabia's capital city",
            region: "Riyadh",
            coverImageURL: "https://example.com/image.jpg",
            pointsOfInterest: [],
            isPremium: true,
            price: 9.99
        ))
    }
} 