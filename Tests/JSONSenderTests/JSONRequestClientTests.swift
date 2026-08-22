import XCTest
@testable import JSONSender

final class JSONRequestClientTests: XCTestCase {
    private let client = JSONRequestClient()

    func testAutomaticUsesHTTPSForPort443() throws {
        let endpoint = HostEndpoint(hostname: "example.com", port: "443", apiPath: "api")

        XCTAssertEqual(
            try client.makeURL(from: endpoint).absoluteString,
            "https://example.com:443/api"
        )
    }

    func testAutomaticUsesHTTPForOtherPorts() throws {
        let endpoint = HostEndpoint(hostname: "localhost", port: "8080", apiPath: "/api")

        XCTAssertEqual(
            try client.makeURL(from: endpoint).absoluteString,
            "http://localhost:8080/api"
        )
    }

    func testAutomaticHonorsSchemeInHostName() throws {
        let endpoint = HostEndpoint(hostname: "https://example.com", port: "8443", apiPath: "/api")

        XCTAssertEqual(
            try client.makeURL(from: endpoint).absoluteString,
            "https://example.com:8443/api"
        )
    }

    func testHTTPSCanBeSelectedForCustomPort() throws {
        let endpoint = HostEndpoint(
            scheme: .https,
            hostname: "example.com",
            port: "8443",
            apiPath: "/api"
        )

        XCTAssertEqual(
            try client.makeURL(from: endpoint).absoluteString,
            "https://example.com:8443/api"
        )
    }

    func testExplicitSelectionOverridesSchemeInHostName() throws {
        let endpoint = HostEndpoint(
            scheme: .http,
            hostname: "https://example.com",
            port: "8080",
            apiPath: "/api"
        )

        XCTAssertEqual(
            try client.makeURL(from: endpoint).absoluteString,
            "http://example.com:8080/api"
        )
    }

    func testLegacyEndpointLoadsAsAutomatic() throws {
        let id = UUID()
        let json = """
        {
          "id": "\(id.uuidString)",
          "isEnabled": true,
          "hostname": "example.com",
          "port": "443",
          "apiPath": "/api"
        }
        """

        let endpoint = try JSONDecoder().decode(HostEndpoint.self, from: Data(json.utf8))

        XCTAssertEqual(endpoint.scheme, .automatic)
    }
}
