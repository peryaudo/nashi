// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_hash_ns_equal_objects(_ r: Recorder) {
    let a = NSDateComponents(); a.year = 2024; a.month = 3
    let b = NSDateComponents(); b.year = 2024; b.month = 3
    r.record("hashEqual", a.hash == b.hash)
    r.record("setCount", Set([a, b]).count)
    r.record("emptyHashEqual", NSDateComponents().hash == NSDateComponents().hash)
}
