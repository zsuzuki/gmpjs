import Foundation

enum ConnectionScheme: String, CaseIterable, Identifiable, Codable {
    case automatic
    case https
    case http

    var id: Self { self }

    var label: String {
        switch self {
        case .automatic:
            return "Auto"
        case .https:
            return "HTTPS"
        case .http:
            return "HTTP"
        }
    }
}

struct HostEndpoint: Identifiable, Hashable, Codable {
    let id: UUID
    var isEnabled: Bool
    var scheme: ConnectionScheme
    var hostname: String
    var port: String
    var apiPath: String

    init(
        id: UUID = UUID(),
        isEnabled: Bool = true,
        scheme: ConnectionScheme = .automatic,
        hostname: String,
        port: String = "8080",
        apiPath: String = "/"
    ) {
        self.id = id
        self.isEnabled = isEnabled
        self.scheme = scheme
        self.hostname = hostname
        self.port = port
        self.apiPath = apiPath
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case isEnabled
        case scheme
        case hostname
        case port
        case apiPath
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        isEnabled = try container.decode(Bool.self, forKey: .isEnabled)
        scheme = try container.decodeIfPresent(ConnectionScheme.self, forKey: .scheme) ?? .automatic
        hostname = try container.decode(String.self, forKey: .hostname)
        port = try container.decode(String.self, forKey: .port)
        apiPath = try container.decode(String.self, forKey: .apiPath)
    }
}
