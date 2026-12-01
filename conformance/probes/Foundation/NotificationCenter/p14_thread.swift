// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p14_thread(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var poster: Thread?
        var sameThread: [Bool] = []
        var mainInside: [Bool] = []
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.p14_thread.A")
    let token = center.addObserver(forName: name, object: nil, queue: nil) { _ in
        log.sameThread.append(Thread.current === log.poster)
        log.mainInside.append(Thread.isMainThread)
    }
    log.poster = Thread.current
    r.record("main_outside", Thread.isMainThread)
    center.post(name: name, object: nil)
    r.record("same_thread", log.sameThread)
    r.record("main_inside", log.mainInside)
    center.removeObserver(token)
}
