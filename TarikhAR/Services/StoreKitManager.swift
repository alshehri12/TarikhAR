//
//  StoreKitManager.swift
//  TarikhAR
//
//  Created by Abdulrahman Alshehri on 08/02/1447 AH.
//

import Foundation
import StoreKit

@MainActor
class StoreKitManager: ObservableObject {
    static let shared = StoreKitManager()
    
    @Published var products: [Product] = []
    @Published var purchasedProductIDs: Set<String> = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Product identifiers
    private let premiumTourProductID = "com.tarikhAR.premiumTour"
    private let subscriptionProductID = "com.tarikhAR.tarikhARPass"
    
    private var productIDs: [String] {
        [premiumTourProductID, subscriptionProductID]
    }
    
    private init() {
        startObservingTransactions()
    }
    
    // MARK: - Product Management
    func loadProducts() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let products = try await Product.products(for: productIDs)
            self.products = products.sorted { $0.price < $1.price }
            await loadPurchasedProducts()
        } catch {
            errorMessage = "Failed to load products: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    private func loadPurchasedProducts() async {
        var purchasedIDs: Set<String> = []
        
        // Check for non-consumable purchases
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                purchasedIDs.insert(transaction.productID)
            }
        }
        
        purchasedProductIDs = purchasedIDs
    }
    
    // MARK: - Purchase Management
    func purchase(_ product: Product) async throws -> Transaction? {
        let result = try await product.purchase()
        
        switch result {
        case .success(let verification):
            switch verification {
            case .verified(let transaction):
                await loadPurchasedProducts()
                await transaction.finish()
                return transaction
            case .unverified:
                throw StoreKitError.verificationFailed
            }
        case .userCancelled:
            return nil
        case .pending:
            throw StoreKitError.purchasePending
        @unknown default:
            throw StoreKitError.unknown
        }
    }
    
    func restore() async {
        try? await AppStore.sync()
        await loadPurchasedProducts()
    }
    
    // MARK: - Subscription Management
    func hasActiveSubscription() async -> Bool {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == subscriptionProductID {
                return true
            }
        }
        return false
    }
    
    func hasPurchasedPremiumTour() -> Bool {
        return purchasedProductIDs.contains(premiumTourProductID)
    }
    
    func canAccessPremiumContent() async -> Bool {
        if hasPurchasedPremiumTour() {
            return true
        }
        
        let hasSubscription = await hasActiveSubscription()
        return hasSubscription
    }
    
    // MARK: - Transaction Observation
    private func startObservingTransactions() {
        Task {
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await loadPurchasedProducts()
                    await transaction.finish()
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    func product(for id: String) -> Product? {
        return products.first { $0.id == id }
    }
    
    func formattedPrice(for product: Product) -> String {
        return product.displayPrice
    }
}

// MARK: - StoreKit Errors
enum StoreKitError: Error, LocalizedError {
    case verificationFailed
    case purchasePending
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .verificationFailed:
            return "Purchase verification failed"
        case .purchasePending:
            return "Purchase is pending approval"
        case .unknown:
            return "An unknown error occurred"
        }
    }
} 