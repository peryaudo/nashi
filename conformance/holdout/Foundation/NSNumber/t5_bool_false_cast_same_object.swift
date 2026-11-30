// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t5_bool_false_cast_same_object(_ r: Recorder) {
    let b: Bool = false
    let cast = b as NSNumber
    r.record("identical", cast === NSNumber(value: false))
}
