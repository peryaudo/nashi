// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v13_description_raw_int32(_ r: Recorder) {
    let v_source: Int32 = 7
    let v = withUnsafeBytes(of: v_source) { NSValue(bytes: $0.baseAddress!, objCType: "i") }
    r.record("description", v.description)
    r.record("debugDescription", v.debugDescription)
}
