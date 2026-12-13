// SPDX-License-Identifier: Apache-2.0
// Compile probe of NotificationQueue: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NotificationQueue(_ r: Recorder) {
    let type: AnyObject.Type = NotificationQueue.self
    _ = type
    r.record("compiled", true)
}
