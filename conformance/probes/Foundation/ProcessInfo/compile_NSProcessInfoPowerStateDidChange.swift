// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_NSProcessInfoPowerStateDidChange(_ r: Recorder) {
    let n: Notification.Name = Notification.Name.NSProcessInfoPowerStateDidChange
    _ = n
    r.record("compiled", true)
}
