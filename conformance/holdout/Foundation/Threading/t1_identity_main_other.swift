// SPDX-License-Identifier: Apache-2.0
// T1 with other inputs (main): the objects of Thread.main and Thread.current kept in constants and
// compared in the other order; isMainThread read from the constants.
import Foundation
import ProbeKit

func probe_Foundation_Threading_t1_identity_main_other(_ r: Recorder) {
    let onMain = Thread.isMainThread
    r.record("on_main", onMain)
    guard onMain else { return }

    let main = Thread.main
    let current = Thread.current
    r.record("current_twice", current === Thread.current)
    r.record("main_twice", Thread.main === main)
    r.record("current_is_main", main === current)
    r.record("isMainThread", [current.isMainThread, main.isMainThread])
}
