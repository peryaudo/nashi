// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_nsnotification_userInfo(_ r: Recorder) {
    let path: KeyPath<NSNotification, [AnyHashable: Any]?> = \NSNotification.userInfo
    _ = path
    r.record("compiled", true)
}
