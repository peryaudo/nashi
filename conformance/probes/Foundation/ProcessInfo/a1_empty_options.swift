// SPDX-License-Identifier: Apache-2.0
// A1: the empty option set has raw value 0.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a1_empty_options(_ r: Recorder) {
    let o: ProcessInfo.ActivityOptions = []
    r.record("raw", String(o.rawValue))
    r.record("empty", o.isEmpty)
}
