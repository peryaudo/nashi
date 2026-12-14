// SPDX-License-Identifier: Apache-2.0
// Spec memo D13.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_tolerance(_ r: Recorder) {
    r.record("minimum", DispatchQueue.main.minimumTolerance.magnitude)
}
