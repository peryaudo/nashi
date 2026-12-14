// SPDX-License-Identifier: Apache-2.0
// Spec memo Q2.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_now(_ r: Recorder) {
    let before = Date()
    let value = OperationQueue().now.date
    let after = Date()
    r.record("inside bracket", before <= value && value <= after)
}
