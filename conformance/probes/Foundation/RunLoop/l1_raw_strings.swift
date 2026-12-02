// SPDX-License-Identifier: Apache-2.0
// L1: the raw strings of the two modes the area declares.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_l1_raw_strings(_ r: Recorder) {
    r.record("default", RunLoop.Mode.default.rawValue)
    r.record("common", RunLoop.Mode.common.rawValue)
}
