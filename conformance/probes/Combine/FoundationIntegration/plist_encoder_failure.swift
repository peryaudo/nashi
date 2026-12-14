// SPDX-License-Identifier: Apache-2.0
// Spec memo C3/C6.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_plist_encoder_failure(_ r: Recorder) {
    struct Value: Encodable {
        struct BadValue: Error {}
        func encode(to encoder: any Encoder) throws { throw BadValue() }
    }
    var receivedError = false
    let token = Just(Value()).encode(encoder: PropertyListEncoder()).sink(
        receiveCompletion: {
            if case .failure = $0 { receivedError = true }
        },
        receiveValue: { _ in }
    )
    r.record("encoding failure", receivedError)
    withExtendedLifetime(token) {}
}
