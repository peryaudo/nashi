// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a3_narrow_int64_5e9_to_32bit(_ r: Recorder) {
    let n = NSNumber(value: Int64(5_000_000_000))
    r.record("int32Value", String(n.int32Value))
    r.record("uint32Value", String(n.uint32Value))
}
