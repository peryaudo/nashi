// SPDX-License-Identifier: Apache-2.0
// C2: NSData(bytes: nil, length: 0): length. May end the process; alone.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_c2_nil_pointer_zero_length(_ r: Recorder) {
    let d = NSData(bytes: nil, length: 0)
    r.record("length", d.length)
}
