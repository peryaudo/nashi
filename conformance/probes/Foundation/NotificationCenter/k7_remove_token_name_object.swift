// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_k7_remove_token_name_object(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.k7_remove_token_name_object.A")
    let token: any NSObjectProtocol = center.addObserver(forName: name, object: nil, queue: nil) { _ in log.calls += 1 }
    center.removeObserver(token, name: name, object: nil)
    center.post(name: name, object: nil)
    r.record("after_removeObserver_name_object", log.calls)
}
