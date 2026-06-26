import SwiftUI

struct ContentView: View {
    @ObservedObject var store: SenderStore

    var body: some View {
        HSplitView {
            SidebarView(store: store)
                .frame(minWidth: 280, idealWidth: 320, maxWidth: 420)

            VSplitView {
                PayloadEditorView(store: store)
                    .frame(minHeight: 300)

                ResultView(resultText: $store.resultText)
                    .frame(minHeight: 220)
            }
            .frame(minWidth: 680)
        }
        .toolbar {
            ToolbarItemGroup {
                Button {
                    store.importSettings()
                } label: {
                    Label("Import Settings", systemImage: "square.and.arrow.down")
                }
                .help("Import settings")

                Button {
                    store.exportSettings()
                } label: {
                    Label("Export Settings", systemImage: "square.and.arrow.up")
                }
                .help("Export settings")
            }

            ToolbarItem(placement: .primaryAction) {
                Button {
                    Task { await store.send() }
                } label: {
                    Label(store.isSending ? "Sending" : "Send", systemImage: "paperplane.fill")
                }
                .keyboardShortcut(.return, modifiers: [.command])
                .disabled(store.isSending)
            }
        }
    }
}
