// SPDX-License-Identifier: Apache-2.0
// Spec memo C4.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_plist_decoder_associated_type(_ r: Recorder) {
    func isData<C: TopLevelDecoder>(_ coder: C) -> Bool { C.Input.self == Data.self }
    r.record("Data", isData(PropertyListDecoder()))
}
