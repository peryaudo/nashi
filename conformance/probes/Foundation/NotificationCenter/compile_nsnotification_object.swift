// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_nsnotification_object(_ r: Recorder) {
    let path: KeyPath<NSNotification, Any?> = \NSNotification.object
    _ = path
    r.record("compiled", true)
}
