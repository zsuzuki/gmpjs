import Foundation

struct SenderSettings: Codable {
    var endpoints: [HostEndpoint]
    var selectedEndpointID: HostEndpoint.ID?
    var payloadBodies: [PayloadBody]
    var selectedPayloadBodyID: PayloadBody.ID?
}
