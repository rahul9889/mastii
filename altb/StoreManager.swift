import Foundation
import StoreKit

struct CustomTransaction {
    var transaction: Transaction?
    var receipt: String?
    var receptijson:[String:Any]?
   
}

// MARK: - StoreManager
@MainActor
class StoreManager: NSObject {
    static let shared = StoreManager()
    
    private override init() {
        super.init()
        listenForTransactions()
    }
    
    var products: [Product] = []
    var purchasedProductIDs: Set<String> = []
    
    // MARK: - Product Fetching
    
    func availableProducts() async -> [Product] {
        products
    }
    
//    func product(with identifier: String) async -> Product? {
//        if products.isEmpty {
//            self.products = await fetchProducts(productIDs: [identifier])
//        }
//        return products.first(where: { $0.id == identifier })
//    }
    func product(with identifier: String) async -> Product? {
        if let cached = products.first(where: { $0.id == identifier }) {
            return cached
        }
        let fetched = await fetchProducts(productIDs: [identifier])
        return fetched.first(where: { $0.id == identifier })
    }
 
    func fetchProducts(productIDs: [String]) async -> [Product] {
        
        print(productIDs, "checking productids")
        
        
        guard !productIDs.isEmpty else { return [] }
        do {
            let fetched = try await Product.products(for: productIDs)
            print("store products", fetched)
            self.products = fetched
            return fetched
        } catch {
            print("Error fetching products:", error)
            return []
        }
    }
    
    // MARK: - Purchase
    
    func purchase(sharedSecret:String,Custouuid :String , product: Product) async throws -> CustomTransaction? {
        // Sandbox-only UUID (replace/remove in production)
        let staticUUID = UUID(uuidString: Custouuid)   ?? UUID()
        let customOption = Product.PurchaseOption.appAccountToken(staticUUID)
      
      
        
        let result = try await product.purchase(options: [customOption])
        
        
        switch result {
        case .success(let verification):
            switch verification {
            case .verified(let transaction):
                print("Purchase successful:", transaction.originalID)
                
                await transaction.finish()
                
                await refreshEntitlements()
                
                guard let receipt = await fetchReceipt() else {
                    throw NSError(domain: "NoReceipt",
                                  code: 404,
                                  userInfo: [NSLocalizedDescriptionKey: "Receipt not found after refresh"])
                }
                
                
                let result = try await verifyReceipt(receiptData: receipt, sharedSecret: sharedSecret)

                // you can add a check if needed
                if result.isEmpty {
                    throw NSError(domain: "NoReceipt",
                                  code: 404,
                                  userInfo: [NSLocalizedDescriptionKey: "Receipt verification failed"])
                }
                
                
                    
                    return CustomTransaction(transaction: transaction, receipt: receipt,receptijson: result)
               
             
                
            case .unverified(_, let error):
                throw error
            }
            
        case .userCancelled:
            throw NSError(domain: "PurchaseCancelled",
                          code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "User cancelled"])
            
        case .pending:
            throw NSError(domain: "PurchasePending",
                          code: 2,
                          userInfo: [NSLocalizedDescriptionKey: "Purchase pending"])
            
        @unknown default:
            throw NSError(domain: "UnknownPurchaseResult", code: 3)
        }
    }
    
    // MARK: - Receipt Fetch
    
     func fetchReceipt() async -> String? {
        guard let receiptURL = Bundle.main.appStoreReceiptURL else {
            print("appStoreReceiptURL is nil")
            return nil
        }
        
        if let data = try? Data(contentsOf: receiptURL), !data.isEmpty {
            return data.base64EncodedString()
        }
        
        // Refresh if missing
        return await withCheckedContinuation { continuation in
            let refresh = SKReceiptRefreshRequest()
            refresh.delegate = ReceiptRequestDelegate { base64 in
                continuation.resume(returning: base64)
            }
            refresh.start()
            print("Requested receipt refresh...")
        }
    }
    
    
    func withreciptfetchReceipt() async -> CustomTransaction? {
       
         
         do {
             try await AppStore.sync()
             guard let receiptData = await fetchReceipt() else {
                 print("No receipt found while restoring purchases.")
                 return nil
             }
             
             // Verify with App Store (or your backend)
             let receiptResult = try await verifyReceipt(
                 receiptData: receiptData,
                 sharedSecret: Globals.subscriotionSharedSecrert
             )
             
             return CustomTransaction(transaction: nil, receipt: receiptData, receptijson: receiptResult)
         }catch{
             print("error", error.localizedDescription)
             return nil
         }
        
        
    }
    
    // MARK: - Verify Receipt
    
    private func verifyReceipt(receiptData: String, sharedSecret: String?) async throws -> [String: Any] {
        func post(to urlString: String, body: [String: Any]) async throws -> [String: Any] {
            guard let url = URL(string: urlString) else {
                throw NSError(domain: "ReceiptValidator",
                              code: -3,
                              userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])
            }
            
            var req = URLRequest(url: url)
            req.httpMethod = "POST"
            req.addValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try? JSONSerialization.data(withJSONObject: body, options: [])
            
            let (data, _) = try await URLSession.shared.data(for: req)
            guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                throw NSError(domain: "ReceiptValidator", code: -3, userInfo: [NSLocalizedDescriptionKey: "Invalid response JSON"])
            }
            
            debugPrint("reciptJson==>>\(json)")
            return json
        }
        
        var payload: [String: Any] = [
            "receipt-data": receiptData,
            "exclude-old-transactions": true
        ]
        if let secret = sharedSecret, !secret.isEmpty {
            payload["password"] = secret
        }
        
        
        let response = try await post(to: "https://buy.itunes.apple.com/verifyReceipt", body: payload)
        
        if let status = response["status"] as? Int {
            switch status {
            case 0:
                return response
            case 21007:
                return try await post(to: "https://sandbox.itunes.apple.com/verifyReceipt", body: payload)
            case 21004:
                throw NSError(domain: "ReceiptValidator",
                              code: 21004,
                              userInfo: [NSLocalizedDescriptionKey: "Your request is pending, please retry after some time."])
            default:
                throw NSError(domain: "ReceiptValidator",
                              code: status,
                              userInfo: [NSLocalizedDescriptionKey: "Receipt verification failed with status \(status)."])
            }
        }
        
        throw NSError(domain: "ReceiptValidator",
                      code: -4,
                      userInfo: [NSLocalizedDescriptionKey: "Missing status in response"])
    }
    
    // MARK: - Entitlements
    
    private func refreshEntitlements() async {
        var purchased = Set<String>()
        for await result in Transaction.currentEntitlements {
            if case .verified(let t) = result {
                purchased.insert(t.productID)
            }
        }
        self.purchasedProductIDs = purchased
    }
    
   
    
    func isPurchased(product: Product) -> Bool {
        purchasedProductIDs.contains(product.id)
    }
    
    // MARK: - Restore
    
    func restorePurchases() async -> String? {
        do {
            // Ask App Store to refresh purchases
            try await AppStore.sync()
            
            // Fetch local receipt (base64 encoded string)
            guard let receiptData = await fetchReceipt() else {
                print("No receipt found while restoring purchases.")
                return nil
            }
            
            // Verify with App Store (or your backend)
            let receiptResult = try await verifyReceipt(
                receiptData: receiptData,
                sharedSecret: Globals.subscriotionSharedSecrert
            )
            
            // If verification succeeded, return the base64 receipt string
            if receiptResult.isEmpty == false {
                print("Receipt verified successfully")
                return receiptData
            } else {
                print("Receipt verification failed")
                return nil
            }
            
        } catch {
            print("Restore error: \(error.localizedDescription)")
            return nil
        }
    }



    // MARK: - Transaction Updates
    
     private func listenForTransactions() {
         Task {
             for await verification in Transaction.updates {
                 switch verification {
                 case .verified(let transaction):
                     await transaction.finish()
                     await refreshEntitlements()
                     
                     if let receipt = await fetchReceipt() {
                         do {
                             let result = try await verifyReceipt(receiptData: receipt,
                                                                  sharedSecret: Globals.subscriotionSharedSecrert)
                             
                             let customTransaction = CustomTransaction(transaction: transaction,
                                                                       receipt: receipt,
                                                                       receptijson: result)
                             
                             // Notify your app that purchase is complete
                             NotificationCenter.default.post(name: .didCompletePurchase,
                                                             object: customTransaction)
                             
                         } catch {
                             print("Receipt verification failed:", error)
                         }
                     }
                 case .unverified(_, let error):
                     print("Transaction unverified:", error.localizedDescription)
                 }
             }
         }
     }
  
 
  

    
}

extension Notification.Name {
    static let didCompletePurchase = Notification.Name("didCompletePurchase")
}

// MARK: - ReceiptRequestDelegate
class ReceiptRequestDelegate: NSObject, SKRequestDelegate {
    
    private let completion: (String?) -> Void
    
    init(completion: @escaping (String?) -> Void) {
        self.completion = completion
    }
    
    func requestDidFinish(_ request: SKRequest) {
        guard let receiptURL = Bundle.main.appStoreReceiptURL,
              let data = try? Data(contentsOf: receiptURL),
              !data.isEmpty else {
            completion(nil)
            return
        }
        completion(data.base64EncodedString())
    }
    
    func request(_ request: SKRequest, didFailWithError error: Error) {
        print("Receipt refresh failed:", error.localizedDescription)
        completion(nil)
    }
}
