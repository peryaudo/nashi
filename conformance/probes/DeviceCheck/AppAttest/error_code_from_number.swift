// SPDX-License-Identifier: Apache-2.0
import Foundation
import DeviceCheck
import ProbeKit

@MainActor
func probe_DeviceCheck_AppAttest_error_code_from_number(_ r: Recorder) {
    for number in [-1, 0, 1, 2, 3, 4, 5, 6] {
        r.record("from\(number)", DCError.Code(rawValue: number)?.rawValue)
    }
}
