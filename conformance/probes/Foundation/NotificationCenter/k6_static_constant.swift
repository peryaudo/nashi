// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

extension Notification.Name {
    static let probeNotificationCenterK6StaticConstant = Notification.Name("probe.NotificationCenter.k6_static_constant.A")
}

func probe_Foundation_NotificationCenter_k6_static_constant(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let token = center.addObserver(forName: .probeNotificationCenterK6StaticConstant, object: nil, queue: nil) { _ in
        log.calls += 1
    }
    center.post(name: .probeNotificationCenterK6StaticConstant, object: nil)
    r.record("after_post_name", log.calls)
    center.post(Notification(name: .probeNotificationCenterK6StaticConstant))
    r.record("after_post_notification", log.calls)
    center.removeObserver(token)
}
