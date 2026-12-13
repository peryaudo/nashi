// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_l3_center_registration_removed(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    weak var weakCenter: NotificationCenter?
    autoreleasepool {
        let log = Log()
        let center = NotificationCenter()
        weakCenter = center
        let token = center.addObserver(forName: Notification.Name("probe.NotificationCenter.l3_center_registration_removed.A"), object: nil, queue: nil) { _ in log.calls += 1 }
        center.removeObserver(token)
    }
    r.record("center_released", weakCenter == nil)
}
