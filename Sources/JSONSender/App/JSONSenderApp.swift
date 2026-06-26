import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }
}

@main
struct JSONSenderApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var store = SenderStore()

    var body: some Scene {
        WindowGroup("JSON Sender") {
            ContentView(store: store)
                .frame(minWidth: 1040, minHeight: 720)
        }
        .commands {
            CommandGroup(after: .newItem) {
                Button("Import Settings...") {
                    store.importSettings()
                }
                .keyboardShortcut("i", modifiers: [.command, .shift])

                Button("Export Settings...") {
                    store.exportSettings()
                }
                .keyboardShortcut("e", modifiers: [.command, .shift])

                Divider()

                Button("Send") {
                    Task { await store.send() }
                }
                .keyboardShortcut(.return, modifiers: [.command])
                .disabled(store.isSending)
            }
        }
    }
}
