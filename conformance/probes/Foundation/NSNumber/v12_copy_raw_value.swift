// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v12_copy_raw_value(_ r: Recorder) {
    let v_source: Int32 = 7
    let v = withUnsafeBytes(of: v_source) { NSValue(bytes: $0.baseAddress!, objCType: "i") }
    let copied = v.copy() as AnyObject
    r.record("identical", copied === v)
    r.record("isEqual", v.isEqual(copied))
}
