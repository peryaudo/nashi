// SPDX-License-Identifier: Apache-2.0
// U1: a format that ends with a line break.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_trailing_newline(_ r: Recorder) {
    NSLog("ends with newline\n")
    r.record("returned", true)
}
