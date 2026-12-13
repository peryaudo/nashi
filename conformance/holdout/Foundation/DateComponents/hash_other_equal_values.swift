// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_hash_other_equal_values(_ r: Recorder) {
    let z = TimeZone(identifier: "Australia/Sydney")!
    let a = DateComponents(timeZone: z, hour: 4, weekOfYear: 9)
    let b = DateComponents(timeZone: z, hour: 4, weekOfYear: 9)
    r.record("equal", a == b)
    r.record("hashEqual", a.hashValue == b.hashValue)
    r.record("setCount", Set([a, b]).count)
}
