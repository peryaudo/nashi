// SPDX-License-Identifier: Apache-2.0
// P8: the platform flags read inside a performActivity block.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p8_flags_during_activity(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    var flags: [Bool] = []
    p.performActivity(options: .userInitiated, reason: "flags") {
        flags = [p.isMacCatalystApp, p.isiOSAppOnMac, p.isiOSAppOnVision]
    }
    r.record("flags", flags)
}
