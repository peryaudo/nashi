// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_n3_canonical_equivalence(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let composed = Notification.Name("probe.NotificationCenter.n3_canonical_equivalence.\u{E9}")
    let decomposed = Notification.Name("probe.NotificationCenter.n3_canonical_equivalence.e\u{301}")
    r.record("names_equal", composed == decomposed)
    r.record("hashes_equal", composed.hashValue == decomposed.hashValue)
    let center = NotificationCenter()
    let token = center.addObserver(forName: composed, object: nil, queue: nil) { _ in log.calls += 1 }
    center.post(name: decomposed, object: nil)
    r.record("post_other_form_calls", log.calls)
    center.post(name: composed, object: nil)
    r.record("post_same_form_calls", log.calls)
    center.removeObserver(token)
}
