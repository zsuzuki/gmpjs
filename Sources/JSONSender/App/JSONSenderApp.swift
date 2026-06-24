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
                Button("Send") {
                    Task { await store.send() }
                }
                .keyboardShortcut(.return, modifiers: [.command])
                .disabled(store.isSending)
            }
        }
    }
}
