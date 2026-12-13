// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_thermalStateDidChangeNotification(_ r: Recorder) {
    let n: Notification.Name = ProcessInfo.thermalStateDidChangeNotification
    _ = n
    r.record("compiled", true)
}
