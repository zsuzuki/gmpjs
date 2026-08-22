import Foundation

struct JSONRequestClient {
    func send(payload: [String: Any], to endpoint: HostEndpoint) async -> [String: Any] {
        let targetDescription = "\(endpoint.hostname):\(endpoint.port)\(endpoint.apiPath)"

        do {
            let url = try makeURL(from: endpoint)
            let payloadData = try JSONSerialization.data(withJSONObject: payload, options: [.sortedKeys])

            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.httpBody = payloadData
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.setValue("application/json", forHTTPHeaderField: "Accept")

            let startedAt = Date()
            let (data, response) = try await URLSession.shared.data(for: request)
            let elapsed = Date().timeIntervalSince(startedAt)
            let httpResponse = response as? HTTPURLResponse

            return [
                "host": endpoint.hostname,
                "url": url.absoluteString,
                "status": httpResponse?.statusCode as Any,
                "durationMs": Int((elapsed * 1000).rounded()),
                "response": JSONFormatter.parseResponse(data: data)
            ]
        } catch {
            return [
                "host": endpoint.hostname,
                "target": targetDescription,
                "error": error.localizedDescription
            ]
        }
    }

    func makeURL(from endpoint: HostEndpoint) throws -> URL {
        let trimmedHost = endpoint.hostname.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasScheme = trimmedHost.contains("://")
        let defaultScheme: String

        switch endpoint.scheme {
        case .automatic:
            defaultScheme = endpoint.port.trimmingCharacters(in: .whitespacesAndNewlines) == "443"
                ? ConnectionScheme.https.rawValue
                : ConnectionScheme.http.rawValue
        case .https, .http:
            defaultScheme = endpoint.scheme.rawValue
        }

        let baseString = hasScheme ? trimmedHost : "\(defaultScheme)://\(trimmedHost)"

        guard var components = URLComponents(string: baseString),
              components.host != nil,
              components.scheme == "http" || components.scheme == "https"
        else {
            throw RequestBuildError.invalidHost(endpoint.hostname)
        }

        if endpoint.scheme != .automatic {
            components.scheme = endpoint.scheme.rawValue
        }

        let trimmedPort = endpoint.port.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedPort.isEmpty {
            guard let port = Int(trimmedPort), (1...65535).contains(port) else {
                throw RequestBuildError.invalidPort(endpoint.port)
            }
            components.port = port
        }

        let trimmedPath = endpoint.apiPath.trimmingCharacters(in: .whitespacesAndNewlines)
        components.path = trimmedPath.isEmpty
            ? "/"
            : (trimmedPath.hasPrefix("/") ? trimmedPath : "/\(trimmedPath)")

        guard let url = components.url else {
            throw RequestBuildError.invalidURL
        }

        return url
    }
}

enum RequestBuildError: LocalizedError {
    case invalidHost(String)
    case invalidPort(String)
    case invalidURL

    var errorDescription: String? {
        switch self {
        case .invalidHost(let value):
            return "Invalid host: \(value)"
        case .invalidPort(let value):
            return "Invalid port: \(value)"
        case .invalidURL:
            return "Could not build URL"
        }
    }
}
