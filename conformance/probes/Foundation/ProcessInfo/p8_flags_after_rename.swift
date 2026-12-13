// SPDX-License-Identifier: Apache-2.0
// P8: the platform flags do not follow the process name.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p8_flags_after_rename(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let original = p.processName
    p.processName = "Mac"
    r.record("flags", [p.isMacCatalystApp, p.isiOSAppOnMac, p.isiOSAppOnVision])
    p.processName = original
}
