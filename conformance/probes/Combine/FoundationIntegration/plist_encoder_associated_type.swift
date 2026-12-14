// SPDX-License-Identifier: Apache-2.0
// Spec memo C3.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_plist_encoder_associated_type(_ r: Recorder) {
    func isData<C: TopLevelEncoder>(_ coder: C) -> Bool { C.Output.self == Data.self }
    r.record("Data", isData(PropertyListEncoder()))
}
