// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s1_stringValue_bool_false(_ r: Recorder) {
    r.record("stringValue", NSNumber(value: false).stringValue)
}
