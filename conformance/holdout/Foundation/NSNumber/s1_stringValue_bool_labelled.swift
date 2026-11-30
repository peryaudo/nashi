// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s1_stringValue_bool_labelled(_ r: Recorder) {
    r.record("true", NSNumber(bool: true).stringValue)
    r.record("false", NSNumber(bool: false).stringValue)
}
