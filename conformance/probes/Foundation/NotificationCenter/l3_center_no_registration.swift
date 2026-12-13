// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_l3_center_no_registration(_ r: Recorder) {
    weak var weakCenter: NotificationCenter?
    autoreleasepool {
        let center = NotificationCenter()
        weakCenter = center
    }
    r.record("center_released", weakCenter == nil)
}
