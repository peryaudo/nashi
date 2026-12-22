// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Am: NotificationCenter.AsyncMessage {
    typealias Subject = Box
    static var name: Notification.Name { Notification.Name("probe.NCM.u12.sequence") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u12_held_sequence_and_center_lifetime(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        weak var weakCenter: NotificationCenter?
        let messages = autoreleasepool {
            let center = NotificationCenter()
            weakCenter = center
            return center.messages(for: Am.self)
        }
        ProbeRunLoop.run(for: 0.05)
        r.record("sequenceKeepsCenter", weakCenter != nil)
        withExtendedLifetime(messages) {}
    }
}
