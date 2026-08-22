import AppKit
import Foundation
import UniformTypeIdentifiers

@MainActor
final class SenderStore: ObservableObject {
    @Published var endpoints: [HostEndpoint] = [
        HostEndpoint(hostname: "localhost", port: "8080", apiPath: "/api"),
        HostEndpoint(isEnabled: false, hostname: "example.com", port: "443", apiPath: "/")
    ] {
        didSet { saveSettings() }
    }
    @Published var selectedEndpointID: HostEndpoint.ID? {
        didSet { saveSettings() }
    }
    @Published var payloadBodies: [PayloadBody] = [
        PayloadBody(
            name: "Body 1",
            items: [
                PayloadItem(key: "message", valueType: .string, stringValue: "Sample"),
                PayloadItem(key: "count", valueType: .number, numberValue: "500"),
                PayloadItem(key: "active", valueType: .boolean, boolValue: true)
            ]
        )
    ] {
        didSet { saveSettings() }
    }
    @Published var selectedPayloadBodyID: PayloadBody.ID? {
        didSet { saveSettings() }
    }
    @Published var resultText = "{\n  \"status\" : \"Ready\"\n}"
    @Published var isSending = false

    private let client = JSONRequestClient()
    private let settingsStore = SettingsStore()
    private var isLoadingSettings = false

    init() {
        loadSettings()
        if selectedEndpointID == nil {
            selectedEndpointID = endpoints.first?.id
        }
        if selectedPayloadBodyID == nil {
            selectedPayloadBodyID = payloadBodies.first?.id
        }
    }

    var selectedEndpointIndex: Int? {
        guard let selectedEndpointID else { return nil }
        return endpoints.firstIndex { $0.id == selectedEndpointID }
    }

    var selectedPayloadBodyIndex: Int? {
        guard let selectedPayloadBodyID else { return nil }
        return payloadBodies.firstIndex { $0.id == selectedPayloadBodyID }
    }

    func addEndpoint() {
        let endpoint = HostEndpoint(hostname: "localhost", port: "8080", apiPath: "/")
        endpoints.append(endpoint)
        selectedEndpointID = endpoint.id
    }

    func removeSelectedEndpoint() {
        guard let selectedEndpointID else { return }
        removeEndpoint(id: selectedEndpointID)
    }

    func duplicateEndpoint(id: HostEndpoint.ID) {
        guard let index = endpoints.firstIndex(where: { $0.id == id }) else { return }
        let source = endpoints[index]
        let duplicate = HostEndpoint(
            isEnabled: source.isEnabled,
            scheme: source.scheme,
            hostname: source.hostname,
            port: source.port,
            apiPath: source.apiPath
        )

        endpoints.insert(duplicate, at: endpoints.index(after: index))
        selectedEndpointID = duplicate.id
    }

    func removeEndpoint(id: HostEndpoint.ID) {
        guard let index = endpoints.firstIndex(where: { $0.id == id }) else { return }
        endpoints.remove(at: index)
        if selectedEndpointID == id {
            selectedEndpointID = endpoints.indices.contains(index)
                ? endpoints[index].id
                : endpoints.last?.id
        }
    }

    func addPayloadItem() {
        ensureSelectedPayloadBody()
        guard let index = selectedPayloadBodyIndex else { return }
        let itemCount = payloadBodies[index].items.count
        payloadBodies[index].items.append(PayloadItem(key: "key\(itemCount + 1)", stringValue: ""))
    }

    func removePayloadItem(id: PayloadItem.ID) {
        guard let index = selectedPayloadBodyIndex else { return }
        payloadBodies[index].items.removeAll { $0.id == id }
    }

    func addPayloadBody() {
        let number = payloadBodies.count + 1
        let body = PayloadBody(
            name: "Body \(number)",
            items: [
                PayloadItem(key: "message", valueType: .string, stringValue: "")
            ]
        )
        payloadBodies.append(body)
        selectedPayloadBodyID = body.id
    }

    func removeSelectedPayloadBody() {
        guard payloadBodies.count > 1, let index = selectedPayloadBodyIndex else { return }
        payloadBodies.remove(at: index)
        selectedPayloadBodyID = payloadBodies.indices.contains(index)
            ? payloadBodies[index].id
            : payloadBodies.last?.id
    }

    func send() async {
        guard !isSending else { return }

        let enabledEndpoints = endpoints.filter(\.isEnabled)
        guard !enabledEndpoints.isEmpty else {
            resultText = JSONFormatter.prettyString(from: ["error": "No enabled hosts"])
            return
        }

        do {
            let payload = try buildPayload()
            isSending = true
            resultText = JSONFormatter.prettyString(from: [
                "status": "Sending",
                "hosts": enabledEndpoints.map(\.hostname),
                "payload": payload
            ])

            let responses = await withTaskGroup(of: [String: Any].self) { group in
                for endpoint in enabledEndpoints {
                    group.addTask {
                        await self.client.send(payload: payload, to: endpoint)
                    }
                }

                var collected: [[String: Any]] = []
                for await response in group {
                    collected.append(response)
                }
                return collected
            }

            resultText = JSONFormatter.prettyString(from: [
                "sentAt": ISO8601DateFormatter().string(from: Date()),
                "request": payload,
                "results": responses.sorted { lhs, rhs in
                    String(describing: lhs["host"] ?? "") < String(describing: rhs["host"] ?? "")
                }
            ])
            isSending = false
        } catch {
            resultText = JSONFormatter.prettyString(from: ["error": error.localizedDescription])
            isSending = false
        }
    }

    func importSettings() {
        let panel = NSOpenPanel()
        panel.title = "Import Settings"
        panel.prompt = "Import"
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.json]

        guard panel.runModal() == .OK, let fileURL = panel.url else { return }

        do {
            let settings = try settingsStore.load(from: fileURL)
            apply(settings)
            saveSettings()
            resultText = JSONFormatter.prettyString(from: [
                "status": "Settings imported",
                "file": fileURL.path
            ])
        } catch {
            resultText = JSONFormatter.prettyString(from: [
                "error": "Could not import settings",
                "detail": error.localizedDescription
            ])
        }
    }

    func exportSettings() {
        let panel = NSSavePanel()
        panel.title = "Export Settings"
        panel.prompt = "Export"
        panel.nameFieldStringValue = "JSONSender-settings.json"
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let fileURL = panel.url else { return }

        do {
            try settingsStore.save(currentSettings(), to: fileURL)
            resultText = JSONFormatter.prettyString(from: [
                "status": "Settings exported",
                "file": fileURL.path
            ])
        } catch {
            resultText = JSONFormatter.prettyString(from: [
                "error": "Could not export settings",
                "detail": error.localizedDescription
            ])
        }
    }

    private func buildPayload() throws -> [String: Any] {
        var payload: [String: Any] = [:]
        ensureSelectedPayloadBody()
        guard let bodyIndex = selectedPayloadBodyIndex else {
            throw PayloadBuildError.missingBody
        }

        for item in payloadBodies[bodyIndex].items where item.isEnabled {
            let key = item.key.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !key.isEmpty else { continue }

            switch item.valueType {
            case .string:
                payload[key] = item.stringValue
            case .number:
                guard let number = NumberParser.parse(item.numberValue) else {
                    throw PayloadBuildError.invalidNumber(key: key, value: item.numberValue)
                }
                payload[key] = number
            case .boolean:
                payload[key] = item.boolValue
            }
        }

        guard JSONSerialization.isValidJSONObject(payload) else {
            throw PayloadBuildError.invalidJSON
        }

        return payload
    }

    private func ensureSelectedPayloadBody() {
        if payloadBodies.isEmpty {
            addPayloadBody()
        } else if selectedPayloadBodyIndex == nil {
            selectedPayloadBodyID = payloadBodies.first?.id
        }
    }

    private func loadSettings() {
        isLoadingSettings = true
        defer { isLoadingSettings = false }

        do {
            guard let settings = try settingsStore.load() else { return }
            apply(settings)
        } catch {
            resultText = JSONFormatter.prettyString(from: [
                "warning": "Could not load saved settings",
                "error": error.localizedDescription
            ])
        }
    }

    private func currentSettings() -> SenderSettings {
        SenderSettings(
            endpoints: endpoints,
            selectedEndpointID: selectedEndpointID,
            payloadBodies: payloadBodies,
            selectedPayloadBodyID: selectedPayloadBodyID
        )
    }

    private func apply(_ settings: SenderSettings) {
        isLoadingSettings = true
        defer { isLoadingSettings = false }

        endpoints = settings.endpoints.isEmpty ? endpoints : settings.endpoints
        payloadBodies = settings.payloadBodies.isEmpty ? payloadBodies : settings.payloadBodies
        selectedEndpointID = endpoints.contains { $0.id == settings.selectedEndpointID }
            ? settings.selectedEndpointID
            : endpoints.first?.id
        selectedPayloadBodyID = payloadBodies.contains { $0.id == settings.selectedPayloadBodyID }
            ? settings.selectedPayloadBodyID
            : payloadBodies.first?.id
    }

    private func saveSettings() {
        guard !isLoadingSettings else { return }

        do {
            try settingsStore.save(currentSettings())
        } catch {
            resultText = JSONFormatter.prettyString(from: [
                "warning": "Could not save settings",
                "error": error.localizedDescription
            ])
        }
    }
}

enum PayloadBuildError: LocalizedError {
    case invalidNumber(key: String, value: String)
    case invalidJSON
    case missingBody

    var errorDescription: String? {
        switch self {
        case .invalidNumber(let key, let value):
            return "\(key) has an invalid number: \(value)"
        case .invalidJSON:
            return "Payload could not be converted to JSON"
        case .missingBody:
            return "No JSON body is selected"
        }
    }
}
