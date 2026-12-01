// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_center_removeObserver(_ r: Recorder) {
    let f: (NotificationCenter) -> (Any) -> Void = NotificationCenter.removeObserver(_:)
    _ = f
    r.record("compiled", true)
}
