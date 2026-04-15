import Foundation

struct Transaction: Codable {
    let id: UUID
    let amount: Double
    let category: String
    let type: String
    let cardId: UUID
    let date: Date

    init(amount: Double, category: String, type: String, cardId: UUID) {
        self.id = UUID()
        self.amount = amount
        self.category = category
        self.type = type
        self.cardId = cardId
        self.date = Date()
    }
}
