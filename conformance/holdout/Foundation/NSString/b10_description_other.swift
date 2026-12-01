// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b10_description_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let texts = ["\\", "tab\there", "'q'"]
    let objects = texts.map { ns($0) }
    r.record("description", objects.map { $0.description })
    r.record("describing", objects.map { String(describing: $0) })
    r.record("interpolation", objects.map { "\($0)" })
    r.record("debugDescription", objects.map { $0.debugDescription })
    r.record("reflecting", objects.map { String(reflecting: $0) })
}
