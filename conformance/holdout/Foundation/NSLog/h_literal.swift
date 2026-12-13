// SPDX-License-Identifier: Apache-2.0
// U1: another format without specifiers.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_h_literal(_ r: Recorder) {
    NSLog("another: plain text, no specifiers\r\n")
    r.record("returned", true)
}
