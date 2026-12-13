// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_l3_center_no_registration_other(_ r: Recorder) {
    weak var weakCenter: NotificationCenter?
    autoreleasepool {
        let first = NotificationCenter()
        let second = NotificationCenter()
        weakCenter = second
        r.record("distinct", first !== second)
    }
    r.record("second_released", weakCenter == nil)
}
