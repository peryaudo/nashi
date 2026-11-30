// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t5_bool_true_literal_same_object(_ r: Recorder) {
    let literal: NSNumber = true
    r.record("identical", literal === NSNumber(value: true))
}
