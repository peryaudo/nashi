// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g9_range_mirror_other(_ r: Recorder) {
    let m = Mirror(reflecting: NSRange(location: 0, length: 11))
    r.record("labels", m.children.map { $0.label ?? "<nil>" })
    r.record("values", m.children.map { ($0.value as? Int).map { String($0) } ?? "<not Int>" })
    r.record("count", m.children.count)
}
