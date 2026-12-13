// SPDX-License-Identifier: Apache-2.0
// U1: a format with a line break inside.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_inner_newline(_ r: Recorder) {
    NSLog("two\nlines")
    r.record("returned", true)
}
