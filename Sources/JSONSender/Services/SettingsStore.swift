import Foundation

struct SettingsStore {
    private let fileManager = FileManager.default
    private let encoder: JSONEncoder
    private let decoder = JSONDecoder()

    init() {
        encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    }

    func load() throws -> SenderSettings? {
        let fileURL = try settingsFileURL(createDirectory: false)
        guard fileManager.fileExists(atPath: fileURL.path) else { return nil }

        return try load(from: fileURL)
    }

    func save(_ settings: SenderSettings) throws {
        let fileURL = try settingsFileURL(createDirectory: true)
        try save(settings, to: fileURL)
    }

    func load(from fileURL: URL) throws -> SenderSettings {
        let data = try Data(contentsOf: fileURL)
        return try decoder.decode(SenderSettings.self, from: data)
    }

    func save(_ settings: SenderSettings, to fileURL: URL) throws {
        let data = try encoder.encode(settings)
        try data.write(to: fileURL, options: [.atomic])
    }

    private func settingsFileURL(createDirectory: Bool) throws -> URL {
        let supportURL = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: createDirectory
        )
        let appDirectory = supportURL.appendingPathComponent("JSONSender", isDirectory: true)

        if createDirectory {
            try fileManager.createDirectory(at: appDirectory, withIntermediateDirectories: true)
        }

        return appDirectory.appendingPathComponent("settings.json")
    }
}
