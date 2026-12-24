// SPDX-License-Identifier: Apache-2.0
import Foundation
import DeviceCheck
import ProbeKit

@MainActor
func probe_DeviceCheck_AppAttest_far_off_numbers_name_nothing(_ r: Recorder) {
    for number in [Int.min, -100, 7, 1000, Int.max] {
        r.record("from\(number < 0 ? "Minus" : "")\(number.magnitude)", DCError.Code(rawValue: number)?.rawValue)
    }
}
