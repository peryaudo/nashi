// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v13_description_raw_double(_ r: Recorder) {
    let v_source: Double = 2.5
    let v = withUnsafeBytes(of: v_source) { NSValue(bytes: $0.baseAddress!, objCType: "d") }
    r.record("description", v.description)
    r.record("debugDescription", v.debugDescription)
}
