// SPDX-License-Identifier: Apache-2.0
// G1: globallyUniqueString is non-empty.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g1_nonempty(_ r: Recorder) {
    r.record("nonempty", !ProcessInfo.processInfo.globallyUniqueString.isEmpty)
}
