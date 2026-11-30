// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t5_bool_true_cast_same_object(_ r: Recorder) {
    let b: Bool = true
    let cast = b as NSNumber
    r.record("identical", cast === NSNumber(value: true))
}
