// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_l1_center_released(_ r: Recorder) {
    final class Captured {}
    final class Holder: @unchecked Sendable {
        let captured: Captured
        var calls = 0
        init(_ captured: Captured) { self.captured = captured }
    }
    weak var weakCenter: NotificationCenter?
    weak var weakCaptured: Captured?
    // The pool drains before the weak references are read, so a pending autorelease cannot
    // keep either object alive.
    autoreleasepool {
        let center = NotificationCenter()
        weakCenter = center
        let holder = Holder(Captured())
        weakCaptured = holder.captured
        _ = center.addObserver(forName: Notification.Name("probe.NotificationCenter.l1_center_released.A"), object: nil, queue: nil) { _ in holder.calls += 1 }
    }
    r.record("center_released", weakCenter == nil)
    r.record("captured_released", weakCaptured == nil)
}
