// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_name_rawValue(_ r: Recorder) {
    let path: KeyPath<NSNotification.Name, String> = \NSNotification.Name.rawValue
    _ = path
    r.record("compiled", true)
}
