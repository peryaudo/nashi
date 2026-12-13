// SPDX-License-Identifier: Apache-2.0
// U1: %c with a CChar.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_char(_ r: Recorder) {
    NSLog("%c", CChar(65))
    r.record("returned", true)
}
