// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_center_removeObserver_name_object(_ r: Recorder) {
    let f: (NotificationCenter) -> (Any, NSNotification.Name?, Any?) -> Void = NotificationCenter.removeObserver(_:name:object:)
    _ = f
    r.record("compiled", true)
}
