// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_unitsStyle_init_rawValue_range(_ r: Recorder) {
    r.record("isNil_neg1", DateComponentsFormatter.UnitsStyle(rawValue: -1) == nil)
    r.record("isNil_0", DateComponentsFormatter.UnitsStyle(rawValue: 0) == nil)
    r.record("isNil_1", DateComponentsFormatter.UnitsStyle(rawValue: 1) == nil)
    r.record("isNil_2", DateComponentsFormatter.UnitsStyle(rawValue: 2) == nil)
    r.record("isNil_3", DateComponentsFormatter.UnitsStyle(rawValue: 3) == nil)
    r.record("isNil_4", DateComponentsFormatter.UnitsStyle(rawValue: 4) == nil)
    r.record("isNil_5", DateComponentsFormatter.UnitsStyle(rawValue: 5) == nil)
    r.record("isNil_6", DateComponentsFormatter.UnitsStyle(rawValue: 6) == nil)
    r.record("isNil_100", DateComponentsFormatter.UnitsStyle(rawValue: 100) == nil)
}
