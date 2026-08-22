import SwiftUI

struct SidebarView: View {
    @ObservedObject var store: SenderStore

    var body: some View {
        VStack(spacing: 0) {
            List(selection: $store.selectedEndpointID) {
                Section {
                    ForEach(store.endpoints) { endpoint in
                        EndpointRow(
                            endpoint: endpoint,
                            isEnabled: enabledBinding(for: endpoint.id)
                        )
                        .tag(endpoint.id)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            store.selectedEndpointID = endpoint.id
                        }
                        .contextMenu {
                            Button {
                                store.duplicateEndpoint(id: endpoint.id)
                            } label: {
                                Label("Duplicate", systemImage: "plus.square.on.square")
                            }

                            Button(role: .destructive) {
                                store.removeEndpoint(id: endpoint.id)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                } header: {
                    HStack {
                        Text("Hosts")
                        Spacer()
                        Button {
                            store.addEndpoint()
                        } label: {
                            Image(systemName: "server.rack")
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .help("Add host")
                        .accessibilityLabel("Add host")
                    }
                }
            }
            .listStyle(.sidebar)

            Divider()

            selectedEndpointEditor
                .padding(14)
        }
    }

    @ViewBuilder
    private var selectedEndpointEditor: some View {
        if let index = store.selectedEndpointIndex {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Host Settings")
                        .font(.headline)
                    Spacer()
                    Button(role: .destructive) {
                        store.removeSelectedEndpoint()
                    } label: {
                        Image(systemName: "trash")
                    }
                    .buttonStyle(.borderless)
                    .help("Remove host")
                }

                Toggle("Enabled", isOn: $store.endpoints[index].isEnabled)

                Picker("Protocol", selection: $store.endpoints[index].scheme) {
                    ForEach(ConnectionScheme.allCases) { scheme in
                        Text(scheme.label).tag(scheme)
                    }
                }
                .pickerStyle(.segmented)
                .help("Auto uses an entered URL scheme, or HTTPS for port 443")

                TextField("Host name", text: $store.endpoints[index].hostname)
                    .textFieldStyle(.roundedBorder)

                HStack {
                    TextField("Port", text: $store.endpoints[index].port)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 92)

                    TextField("API path", text: $store.endpoints[index].apiPath)
                        .textFieldStyle(.roundedBorder)
                }
            }
        } else {
            VStack(spacing: 10) {
                Text("No Host Selected")
                    .foregroundStyle(.secondary)
                Button("Add Host") {
                    store.addEndpoint()
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func enabledBinding(for id: HostEndpoint.ID) -> Binding<Bool> {
        Binding {
            store.endpoints.first { $0.id == id }?.isEnabled ?? false
        } set: { newValue in
            guard let index = store.endpoints.firstIndex(where: { $0.id == id }) else { return }
            store.endpoints[index].isEnabled = newValue
        }
    }
}

private struct EndpointRow: View {
    let endpoint: HostEndpoint
    @Binding var isEnabled: Bool

    var body: some View {
        HStack(spacing: 10) {
            Toggle("", isOn: $isEnabled)
                .labelsHidden()

            VStack(alignment: .leading, spacing: 2) {
                Text(endpoint.hostname.isEmpty ? "Untitled host" : endpoint.hostname)
                    .lineLimit(1)

                Text(endpointSummary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 3)
    }

    private var endpointSummary: String {
        let scheme = endpoint.scheme == .automatic ? "Auto" : endpoint.scheme.label
        return "\(scheme) · \(endpoint.port)\(endpoint.apiPath)"
    }
}
