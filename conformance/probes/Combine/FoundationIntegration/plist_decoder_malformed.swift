// SPDX-License-Identifier: Apache-2.0
// Spec memo C4.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_plist_decoder_malformed(_ r: Recorder) {
    enum Outcome: String { case corrupt, otherError, finished, pending }
    var outcome = Outcome.pending
    let token = Just(Data([0xFF, 0x00])).decode(type: [Int].self, decoder: PropertyListDecoder()).sink(
        receiveCompletion: {
            switch $0 {
            case .failure(DecodingError.dataCorrupted): outcome = .corrupt
            case .failure: outcome = .otherError
            case .finished: outcome = .finished
            }
        },
        receiveValue: { _ in }
    )
    r.record("outcome", outcome.rawValue)
    withExtendedLifetime(token) {}
}
