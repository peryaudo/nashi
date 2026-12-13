// SPDX-License-Identifier: Apache-2.0
// Holdout: the platform flags read twice.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_flags_stable(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let read = { [p.isiOSAppOnVision, p.isiOSAppOnMac, p.isMacCatalystApp] }
    r.record("same", read() == read())
}
