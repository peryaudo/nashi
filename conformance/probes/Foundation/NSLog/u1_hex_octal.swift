// SPDX-License-Identifier: Apache-2.0
// U1: %x, %X and %o.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_hex_octal(_ r: Recorder) {
    NSLog("%x %X %o", 255, 255, 8)
    r.record("returned", true)
}
