import Foundation

struct HostEndpoint: Identifiable, Hashable, Codable {
    let id: UUID
    var isEnabled: Bool
    var hostname: String
    var port: String
    var apiPath: String

    init(
        id: UUID = UUID(),
        isEnabled: Bool = true,
        hostname: String,
        port: String = "8080",
        apiPath: String = "/"
    ) {
        self.id = id
        self.isEnabled = isEnabled
        self.hostname = hostname
        self.port = port
        self.apiPath = apiPath
    }
}
