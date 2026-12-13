// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_l3_center_token_discarded(_ r: Recorder) {
    final class Captured {}
    final class Holder: @unchecked Sendable {
        let captured: Captured
        init(_ captured: Captured) { self.captured = captured }
    }
    weak var weakCenter: NotificationCenter?
    weak var weakCaptured: Captured?
    autoreleasepool {
        let center = NotificationCenter()
        weakCenter = center
        let holder = Holder(Captured())
        weakCaptured = holder.captured
        _ = center.addObserver(forName: Notification.Name("probe.NotificationCenter.l3_center_token_discarded.A"), object: nil, queue: nil) { _ in _ = holder }
    }
    r.record("center_released", weakCenter == nil)
    r.record("captured_released", weakCaptured == nil)
}
