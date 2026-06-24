import Foundation

enum PayloadValueType: String, CaseIterable, Identifiable, Codable {
    case string = "String"
    case number = "Number"
    case boolean = "Boolean"

    var id: String { rawValue }
}

struct PayloadItem: Identifiable, Hashable, Codable {
    let id: UUID
    var isEnabled: Bool
    var key: String
    var valueType: PayloadValueType
    var stringValue: String
    var numberValue: String
    var boolValue: Bool

    init(
        id: UUID = UUID(),
        isEnabled: Bool = true,
        key: String,
        valueType: PayloadValueType = .string,
        stringValue: String = "",
        numberValue: String = "0",
        boolValue: Bool = false
    ) {
        self.id = id
        self.isEnabled = isEnabled
        self.key = key
        self.valueType = valueType
        self.stringValue = stringValue
        self.numberValue = numberValue
        self.boolValue = boolValue
    }
}
