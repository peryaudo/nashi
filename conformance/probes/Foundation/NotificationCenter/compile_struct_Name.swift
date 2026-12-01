// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_struct_Name(_ r: Recorder) {
    let type: Any.Type = NSNotification.Name.self
    r.record("isClass", type is AnyClass)
}
