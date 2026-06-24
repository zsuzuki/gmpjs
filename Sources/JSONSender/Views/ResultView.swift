import SwiftUI

struct ResultView: View {
    @Binding var resultText: String

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Result")
                    .font(.headline)

                Spacer()

                Button {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(resultText, forType: .string)
                } label: {
                    Label("Copy", systemImage: "doc.on.doc")
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            Divider()

            TextEditor(text: $resultText)
                .font(.system(.body, design: .monospaced))
                .scrollContentBackground(.hidden)
                .padding(12)
        }
    }
}
