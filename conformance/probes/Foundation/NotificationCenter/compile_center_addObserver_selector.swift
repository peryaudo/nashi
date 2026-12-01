// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_center_addObserver_selector(_ r: Recorder) {
    let f: (NotificationCenter) -> (Any, Selector, NSNotification.Name?, Any?) -> Void = NotificationCenter.addObserver(_:selector:name:object:)
    _ = f
    r.record("compiled", true)
}
