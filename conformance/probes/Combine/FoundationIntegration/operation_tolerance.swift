// SPDX-License-Identifier: Apache-2.0
// Spec memo Q2.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_tolerance(_ r: Recorder) {
    r.record("minimum", OperationQueue().minimumTolerance.timeInterval)
}
