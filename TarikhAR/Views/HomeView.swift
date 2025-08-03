//
//  HomeView.swift
//  TarikhAR
//
//  Created by Abdulrahman Alshehri on 08/02/1447 AH.
//

import SwiftUI
import MapKit

struct HomeView: View {
    @StateObject private var toursViewModel = ToursViewModel()
    @StateObject private var locationService = LocationService.shared
    @State private var cameraPosition = MapCameraPosition.region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 24.7136, longitude: 46.6753), // Riyadh center
            span: MKCoordinateSpan(latitudeDelta: 0.5, longitudeDelta: 0.5)
        )
    )
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Map Section
                mapSection
                
                // Tours List Section
                toursListSection
            }
            .navigationTitle("TarikhAR")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $toursViewModel.searchText, prompt: "Search tours...")
            .task {
                await toursViewModel.fetchTours()
            }
            .refreshable {
                await toursViewModel.fetchTours()
            }
        }
    }
    
    private var mapSection: some View {
        Map(position: $cameraPosition) {
            ForEach(toursViewModel.filteredTours, id: \.id) { tour in
                ForEach(tour.pointsOfInterest, id: \.id) { poi in
                    Annotation(poi.name, coordinate: poi.coordinate) {
                        NavigationLink(destination: TourDetailView(tour: tour)) {
                            VStack {
                                Image(systemName: "building.2.crop.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.accentColor)
                                    .background(Color.white)
                                    .clipShape(Circle())
                                Text(tour.name)
                                    .font(.caption)
                                    .padding(4)
                                    .background(Color.white.opacity(0.8))
                                    .cornerRadius(4)
                            }
                        }
                    }
                }
            }
            
            if let userLocation = locationService.currentLocation {
                Annotation("Your Location", coordinate: userLocation.coordinate) {
                    Image(systemName: "location.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
        }
        .frame(height: 300)
        .cornerRadius(12)
        .padding(.horizontal)
    }
    
    private var toursListSection: some View {
        VStack(alignment: .leading) {
            Text("Available Tours")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.horizontal)
                .padding(.top)
            
            if toursViewModel.isLoading {
                ProgressView("Loading tours...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let errorMessage = toursViewModel.errorMessage {
                ErrorView(message: errorMessage) {
                    Task {
                        await toursViewModel.fetchTours()
                    }
                }
                .padding()
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(toursViewModel.filteredTours, id: \.id) { tour in
                            TourRowView(tour: tour)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
}

struct TourRowView: View {
    let tour: Tour
    @StateObject private var persistenceService = PersistenceService.shared
    
    var body: some View {
        NavigationLink(destination: TourDetailView(tour: tour)) {
            HStack {
                AsyncImage(url: URL(string: tour.coverImageURL)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay(
                            Image(systemName: "photo")
                                .foregroundColor(.gray)
                        )
                }
                .frame(width: 80, height: 80)
                .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(tour.name)
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        if tour.isPremium {
                            Image(systemName: "crown.fill")
                                .foregroundColor(.orange)
                                .font(.caption)
                        }
                    }
                    
                    Text(tour.region)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text(tour.tourDescription)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                    
                    HStack {
                        Text("\(tour.pointsOfInterest.count) POIs")
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.accentColor.opacity(0.2))
                            .cornerRadius(4)
                        
                        Spacer()
                        
                        if let price = tour.price {
                            Text("$\(price, specifier: "%.2f")")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.accentColor)
                        }
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ErrorView: View {
    let message: String
    let retryAction: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundColor(.orange)
            
            Text("Error")
                .font(.title2)
                .fontWeight(.bold)
            
            Text(message)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            
            Button("Try Again", action: retryAction)
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

#Preview {
    HomeView()
} 