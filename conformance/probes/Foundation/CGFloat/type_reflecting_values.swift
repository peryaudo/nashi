// SPDX-License-Identifier: Apache-2.0
// String(reflecting:) of collections that hold CGFloat.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_type_reflecting_values(_ r: Recorder) {
    r.record("array", String(reflecting: [CGFloat(1)]))
    r.record("optional", String(reflecting: Optional(CGFloat(1))))
    r.record("arrayType", String(reflecting: [CGFloat].self))
}
