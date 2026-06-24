import Foundation

struct PayloadBody: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    var items: [PayloadItem]

    init(id: UUID = UUID(), name: String, items: [PayloadItem]) {
        self.id = id
        self.name = name
        self.items = items
    }
}
