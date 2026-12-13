// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_unitsStyle_init_rawValue_other(_ r: Recorder) {
    r.record("isNil_neg100", DateComponentsFormatter.UnitsStyle(rawValue: -100) == nil)
    r.record("isNil_neg2", DateComponentsFormatter.UnitsStyle(rawValue: -2) == nil)
    r.record("isNil_7", DateComponentsFormatter.UnitsStyle(rawValue: 7) == nil)
    r.record("isNil_42", DateComponentsFormatter.UnitsStyle(rawValue: 42) == nil)
    r.record("isNil_9223372036854775807", DateComponentsFormatter.UnitsStyle(rawValue: 9223372036854775807) == nil)
}
