import Foundation

enum JSONFormatter {
    static func prettyString(from object: Any) -> String {
        guard JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys]),
              let string = String(data: data, encoding: .utf8)
        else {
            return String(describing: object)
        }

        return string
    }

    static func parseResponse(data: Data) -> Any {
        guard !data.isEmpty else { return NSNull() }

        if let json = try? JSONSerialization.jsonObject(with: data, options: []) {
            return json
        }

        return String(data: data, encoding: .utf8) ?? "<non-UTF8 response>"
    }
}
