// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class ProtocolPropertyPayload: NSObject {
    let payload: Int

    init(_ payload: Int) {
        self.payload = payload
    }

    override func isEqual(_ object: Any?) -> Bool {
        (object as? ProtocolPropertyPayload)?.payload == payload
    }

    override var hash: Int { payload }
}

func probe_Foundation_URLProtocol_property_equality_custom_payload(_ r: Recorder) {
    let url = URL(string: "https://example.invalid/resource")!

    func request(with property: ProtocolPropertyPayload) -> URLRequest {
        let request = NSMutableURLRequest(url: url)
        URLProtocol.setProperty(property, forKey: "item", in: request)
        return request as URLRequest
    }

    let original = request(with: ProtocolPropertyPayload(17))
    let matching = request(with: ProtocolPropertyPayload(17))
    let differing = request(with: ProtocolPropertyPayload(23))
    r.record("matchingPayloadsEqual", original == matching)
    r.record("differingPayloadsEqual", original == differing)
}
