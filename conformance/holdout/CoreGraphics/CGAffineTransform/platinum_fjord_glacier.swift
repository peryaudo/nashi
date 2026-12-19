// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_platinum_fjord_glacier(_ r: Recorder) {
    let mirror = Mirror(reflecting: CGAffineTransform(a: 8, b: -1, c: 7, d: 3, tx: -2, ty: 4))
    let types: [Any.Type] = [CGFloat.self, CGFloat.self, CGFloat.self, CGFloat.self, CGFloat.self, CGFloat.self]
    r.record("labels", mirror.children.map { $0.label ?? "" })
    r.record("style", String(describing: mirror.displayStyle))
    r.record("subjectMatches", mirror.subjectType == CGAffineTransform.self)
    r.record("typesMatch", zip(mirror.children, types).map { type(of: $0.0.value) == $0.1 })
}
