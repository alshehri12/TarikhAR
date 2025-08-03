//
//  ToursViewModel.swift
//  TarikhAR
//
//  Created by Abdulrahman Alshehri on 08/02/1447 AH.
//

import Foundation
import SwiftUI

@MainActor
class ToursViewModel: ObservableObject {
    @Published var tours: [Tour] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    
    private let networkService = NetworkService.shared
    private let persistenceService = PersistenceService.shared
    
    var filteredTours: [Tour] {
        if searchText.isEmpty {
            return tours
        } else {
            return tours.filter { tour in
                tour.name.localizedCaseInsensitiveContains(searchText) ||
                tour.region.localizedCaseInsensitiveContains(searchText) ||
                tour.tourDescription.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    func fetchTours() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedTours = try await networkService.fetchTours()
            tours = fetchedTours
        } catch {
            errorMessage = "Failed to load tours: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func saveTourForOffline(_ tour: Tour) {
        persistenceService.saveTour(tour)
    }
    
    func loadOfflineTours() {
        tours = persistenceService.getOfflineTours()
    }
} 