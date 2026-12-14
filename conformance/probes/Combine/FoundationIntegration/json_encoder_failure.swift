// SPDX-License-Identifier: Apache-2.0
// Spec memo C1/C5.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_json_encoder_failure(_ r: Recorder) {
    struct Value: Encodable {
        struct BadValue: Error {}
        func encode(to encoder: any Encoder) throws { throw BadValue() }
    }
    var receivedError = false
    let token = Just(Value()).encode(encoder: JSONEncoder()).sink(
        receiveCompletion: {
            if case .failure(let error) = $0 { receivedError = error is Value.BadValue }
        },
        receiveValue: { _ in }
    )
    r.record("forwarded error", receivedError)
    withExtendedLifetime(token) {}
}
