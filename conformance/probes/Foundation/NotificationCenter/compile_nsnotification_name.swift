// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_nsnotification_name(_ r: Recorder) {
    let path: KeyPath<NSNotification, NSNotification.Name> = \NSNotification.name
    _ = path
    r.record("compiled", true)
}
