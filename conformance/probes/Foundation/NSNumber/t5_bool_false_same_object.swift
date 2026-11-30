// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t5_bool_false_same_object(_ r: Recorder) {
    r.record("identical", NSNumber(value: false) === NSNumber(value: false))
}
