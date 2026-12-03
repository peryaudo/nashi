// SPDX-License-Identifier: Apache-2.0
// T1 (main): Thread.current read twice is one object, Thread.main read twice is one object, and on
// the main thread the two are the same; isMainThread of both is true.
import Foundation
import ProbeKit

func probe_Foundation_Threading_t1_identity_main(_ r: Recorder) {
    let onMain = Thread.isMainThread
    r.record("on_main", onMain)
    guard onMain else { return }

    r.record("current_twice", Thread.current === Thread.current)
    r.record("main_twice", Thread.main === Thread.main)
    r.record("current_is_main", Thread.current === Thread.main)
    r.record("isMainThread", [Thread.current.isMainThread, Thread.main.isMainThread])
}
