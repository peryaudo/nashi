// SPDX-License-Identifier: Apache-2.0
// K7: range(of:options:in:) with options left out.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k7_range_of_in_default_options(_ r: Recorder) {
    let f: (NSData, Data, NSRange) -> NSRange = { $0.range(of: $1, in: $2) }
    _ = f
    r.record("compiled", true)
}
