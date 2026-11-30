// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t5_bool_false_literal_same_object(_ r: Recorder) {
    let literal: NSNumber = false
    r.record("identical", literal === NSNumber(value: false))
}
