// SPDX-License-Identifier: Apache-2.0
// Spec memo D12.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_now(_ r: Recorder) {
    let before = DispatchTime.now()
    let now = DispatchQueue.main.now.dispatchTime
    let after = DispatchTime.now()
    r.record("inside bracket", before <= now && now <= after)
}
