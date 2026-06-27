import SwiftUI

struct PayloadEditorView: View {
    @ObservedObject var store: SenderStore

    var body: some View {
        VStack(spacing: 0) {
            PayloadBodyTabs(store: store)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)

            Divider()

            HStack {
                if let bodyIndex = store.selectedPayloadBodyIndex {
                    TextField("Body name", text: $store.payloadBodies[bodyIndex].name)
                        .textFieldStyle(.plain)
                        .font(.headline)
                        .frame(maxWidth: 280, alignment: .leading)
                } else {
                    Text("JSON Body")
                        .font(.headline)
                }
                Spacer()
                Button {
                    store.addPayloadItem()
                } label: {
                    Image(systemName: "plus.square.on.square")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .help("Add field")
                .accessibilityLabel("Add field")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Divider()

            GeometryReader { proxy in
                let metrics = PayloadRowMetrics(width: proxy.size.width)

                VStack(spacing: 8) {
                    PayloadHeaderRow(metrics: metrics)

                    Divider()

                    if let bodyIndex = store.selectedPayloadBodyIndex {
                        ScrollView(.vertical) {
                            VStack(spacing: 8) {
                                ForEach($store.payloadBodies[bodyIndex].items) { $item in
                                    PayloadItemRow(item: $item, metrics: metrics) {
                                        store.removePayloadItem(id: item.id)
                                    }
                                    .opacity(item.isEnabled ? 1 : 0.55)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    } else {
                        Text("No Body Selected")
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .padding(16)
            }

            Spacer(minLength: 0)
        }
    }
}

private struct PayloadBodyTabs: View {
    @ObservedObject var store: SenderStore
    @State private var isShowingDeleteConfirmation = false

    var body: some View {
        HStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(store.payloadBodies) { body in
                        Button {
                            store.selectedPayloadBodyID = body.id
                        } label: {
                            Text(body.name)
                                .lineLimit(1)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .frame(minWidth: 72)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .tint(store.selectedPayloadBodyID == body.id ? .accentColor : nil)
                    }
                }
            }

            Button {
                store.addPayloadBody()
            } label: {
                Image(systemName: "doc.badge.plus")
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .help("Add body")
            .accessibilityLabel("Add body")

            Button(role: .destructive) {
                isShowingDeleteConfirmation = true
            } label: {
                Image(systemName: "trash")
            }
            .buttonStyle(.borderless)
            .controlSize(.small)
            .disabled(store.payloadBodies.count <= 1)
            .help("Remove body")
            .accessibilityLabel("Remove body")
        }
        .confirmationDialog(
            "Delete this JSON body?",
            isPresented: $isShowingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                store.removeSelectedPayloadBody()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes the selected body and all of its fields.")
        }
    }
}

private struct PayloadRowMetrics {
    let toggleWidth: CGFloat = 28
    let typeWidth: CGFloat = 130
    let actionWidth: CGFloat = 28
    let spacing: CGFloat = 12
    let keyWidth: CGFloat
    let valueWidth: CGFloat

    init(width: CGFloat) {
        let horizontalPadding: CGFloat = 32
        let fixedWidth = toggleWidth + typeWidth + actionWidth + (spacing * 4) + horizontalPadding
        let flexibleWidth = max(360, width - fixedWidth)
        keyWidth = max(150, flexibleWidth * 0.42)
        valueWidth = max(190, flexibleWidth * 0.58)
    }
}

private struct PayloadHeaderRow: View {
    let metrics: PayloadRowMetrics

    var body: some View {
        HStack(spacing: metrics.spacing) {
            Text("")
                .frame(width: metrics.toggleWidth)
            Text("Key")
                .frame(width: metrics.keyWidth, alignment: .leading)
            Text("Type")
                .frame(width: metrics.typeWidth, alignment: .leading)
            Text("Value")
                .frame(width: metrics.valueWidth, alignment: .leading)
            Text("")
                .frame(width: metrics.actionWidth)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(.secondary)
    }
}

private struct PayloadItemRow: View {
    @Binding var item: PayloadItem
    let metrics: PayloadRowMetrics
    let remove: () -> Void

    var body: some View {
        HStack(spacing: metrics.spacing) {
            Toggle("", isOn: $item.isEnabled)
                .labelsHidden()
                .frame(width: metrics.toggleWidth)

            TextField("key", text: $item.key)
                .textFieldStyle(.roundedBorder)
                .frame(width: metrics.keyWidth)

            Picker("", selection: $item.valueType) {
                ForEach(PayloadValueType.allCases) { type in
                    Text(type.rawValue).tag(type)
                }
            }
            .labelsHidden()
            .frame(width: metrics.typeWidth)

            PayloadValueInput(item: $item)
                .frame(width: metrics.valueWidth)

            Button(role: .destructive) {
                remove()
            } label: {
                Image(systemName: "minus.circle")
            }
            .buttonStyle(.borderless)
            .help("Remove field")
            .frame(width: metrics.actionWidth)
        }
    }
}

private struct PayloadValueInput: View {
    @Binding var item: PayloadItem

    var body: some View {
        switch item.valueType {
        case .string:
            TextField("value", text: $item.stringValue)
                .textFieldStyle(.roundedBorder)
        case .number:
            NumberValueInput(value: $item.numberValue)
        case .boolean:
            Picker("", selection: $item.boolValue) {
                Text("true").tag(true)
                Text("false").tag(false)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .frame(width: 130)
        }
    }
}

private struct NumberValueInput: View {
    @Binding var value: String

    private var canAdjust: Bool {
        parsedValue != nil
    }

    private var parsedValue: Double? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let parsed = Double(trimmed), parsed.isFinite else {
            return nil
        }
        return parsed
    }

    var body: some View {
        HStack(spacing: 6) {
            Button {
                adjust(by: -1)
            } label: {
                Image(systemName: "minus")
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(!canAdjust)
            .help("Subtract 1")
            .accessibilityLabel("Subtract 1")

            TextField("0", text: $value)
                .textFieldStyle(.roundedBorder)

            Button {
                adjust(by: 1)
            } label: {
                Image(systemName: "plus")
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(!canAdjust)
            .help("Add 1")
            .accessibilityLabel("Add 1")
        }
    }

    private func adjust(by delta: Int64) {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)

        if let intValue = Int64(trimmed), String(intValue) == trimmed {
            let (adjusted, overflow) = intValue.addingReportingOverflow(delta)
            guard !overflow else { return }
            value = String(adjusted)
            return
        }

        guard let parsedValue else { return }
        value = format(parsedValue + Double(delta))
    }

    private func format(_ number: Double) -> String {
        if number.rounded(.towardZero) == number,
           number >= Double(Int64.min),
           number <= Double(Int64.max) {
            return String(Int64(number))
        }

        return String(number)
    }
}
