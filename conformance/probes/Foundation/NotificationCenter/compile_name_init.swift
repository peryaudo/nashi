// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_name_init(_ r: Recorder) {
    let f: (String) -> NSNotification.Name = NSNotification.Name.init(_:)
    _ = f
    r.record("compiled", true)
}
