// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_transform_mirror(_ r: Recorder) {
    let mirror = Mirror(reflecting: CGAffineTransform(a: 2, b: 3, c: -4, d: 5, tx: 7, ty: -11))
    let types: [Any.Type] = [CGFloat.self, CGFloat.self, CGFloat.self, CGFloat.self, CGFloat.self, CGFloat.self]
    r.record("labels", mirror.children.map { $0.label ?? "" })
    r.record("style", String(describing: mirror.displayStyle))
    r.record("subjectMatches", mirror.subjectType == CGAffineTransform.self)
    r.record("typesMatch", zip(mirror.children, types).map { type(of: $0.0.value) == $0.1 })
}
