// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_mirror_1970_date(_ r: Recorder) {
    let mirror = Mirror(reflecting: Date(timeIntervalSince1970: 0.5))
    r.record("labels", mirror.children.map { $0.label })
    r.record("firstAsDouble", mirror.children.first?.value as? Double)
    r.record("firstAsString", mirror.children.first?.value as? String)
    r.record("isStruct", mirror.displayStyle == .struct)
}
