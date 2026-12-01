// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_struct_Notification(_ r: Recorder) {
    let type: Any.Type = Notification.self
    r.record("isClass", type is AnyClass)
}
