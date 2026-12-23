// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_compile_CGLayer(_ r: Recorder) {
    func hashable<T: Hashable>(_: T.Type) {}
    hashable(CGLayer.self)
    let _: (CGLayer, CGLayer) -> Bool = (==)
    let _: KeyPath<CGLayer, Int> = \CGLayer.hashValue
    let _: (CGLayer, inout Hasher) -> Void = { $0.hash(into: &$1) }

    let _: (CGContext, CGSize, CFDictionary?) -> CGLayer? = CGLayer.init(_:size:auxiliaryInfo:)
    let _: KeyPath<CGLayer, CGContext?> = \CGLayer.context
    let _: KeyPath<CGLayer, CGSize> = \CGLayer.size
    let _: () -> CFTypeID = { CGLayer.typeID }
    r.record("compiles", true)
}
