// SPDX-License-Identifier: Apache-2.0
// P8: the three platform flags in the simulator.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p8_catalyst_flags(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    r.record("isMacCatalystApp", p.isMacCatalystApp)
    r.record("isiOSAppOnMac", p.isiOSAppOnMac)
    r.record("isiOSAppOnVision", p.isiOSAppOnVision)
}
