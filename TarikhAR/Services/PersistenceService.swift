//
//  PersistenceService.swift
//  TarikhAR
//
//  Created by Abdulrahman Alshehri on 08/02/1447 AH.
//

import Foundation
import SwiftData

class PersistenceService: ObservableObject {
    static let shared = PersistenceService()
    
    private var modelContainer: ModelContainer
    private var modelContext: ModelContext
    
    private init() {
        do {
            modelContainer = try ModelContainer(for: Tour.self, PointOfInterest.self, ARContent.self)
            modelContext = ModelContext(modelContainer)
        } catch {
            fatalError("Failed to initialize SwiftData container: \(error)")
        }
    }
    
    // MARK: - Tour Operations
    func saveTour(_ tour: Tour) {
        do {
            modelContext.insert(tour)
            try modelContext.save()
        } catch {
            print("Failed to save tour: \(error)")
        }
    }
    
    func getOfflineTours() -> [Tour] {
        do {
            let descriptor = FetchDescriptor<Tour>()
            return try modelContext.fetch(descriptor)
        } catch {
            print("Failed to fetch tours: \(error)")
            return []
        }
    }
    
    func getTour(by id: UUID) -> Tour? {
        do {
            let descriptor = FetchDescriptor<Tour>(predicate: #Predicate { $0.id == id })
            return try modelContext.fetch(descriptor).first
        } catch {
            print("Failed to fetch tour by ID: \(error)")
            return nil
        }
    }
    
    func deleteTour(_ tour: Tour) {
        do {
            modelContext.delete(tour)
            try modelContext.save()
        } catch {
            print("Failed to delete tour: \(error)")
        }
    }
    
    func isTourSavedOffline(_ tour: Tour) -> Bool {
        return getTour(by: tour.id) != nil
    }
    
    // MARK: - Data Management
    func clearAllData() {
        do {
            try modelContext.delete(model: Tour.self)
            try modelContext.delete(model: PointOfInterest.self)
            try modelContext.delete(model: ARContent.self)
            try modelContext.save()
        } catch {
            print("Failed to clear all data: \(error)")
        }
    }
    
    func getModelContainer() -> ModelContainer {
        return modelContainer
    }
} 