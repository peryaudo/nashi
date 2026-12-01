// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_class_NotificationCenter(_ r: Recorder) {
    let type: NSObject.Type = NotificationCenter.self
    _ = type
    r.record("compiled", true)
}
