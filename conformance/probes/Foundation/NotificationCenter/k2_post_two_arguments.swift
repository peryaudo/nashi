// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_k2_post_two_arguments(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
        var userInfoNil: [Bool] = []
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.k2_post_two_arguments.A")
    let token = center.addObserver(forName: name, object: nil, queue: nil) { note in
        log.calls += 1
        log.userInfoNil.append(note.userInfo == nil)
    }
    center.post(name: name, object: nil)
    r.record("calls", log.calls)
    r.record("userInfo_nil", log.userInfoNil)
    center.removeObserver(token)
}
