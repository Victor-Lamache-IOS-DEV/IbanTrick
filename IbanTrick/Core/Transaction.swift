import Foundation

struct Transaction: Codable, Identifiable, Equatable {
    var id: UUID
    var merchant: String
    var date: Date
    var amount: Decimal
}
