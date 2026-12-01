// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_name_init_rawValue(_ r: Recorder) {
    let f: (String) -> NSNotification.Name = NSNotification.Name.init(rawValue:)
    _ = f
    r.record("compiled", true)
}
