// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_x8_init_failureReason(_ r: Recorder) {
    r.record("before", true)
    let e = NSError()
    r.record("failureReason_is_nil", e.localizedFailureReason == nil)
}
