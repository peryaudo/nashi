// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_compile_CGDataConsumer(_ r: Recorder) {
    func hashable<T: Hashable>(_: T.Type) {}
    hashable(CGDataConsumer.self)
    let _: (CGDataConsumer, CGDataConsumer) -> Bool = (==)
    let _: KeyPath<CGDataConsumer, Int> = \CGDataConsumer.hashValue
    let _: (CGDataConsumer, inout Hasher) -> Void = { $0.hash(into: &$1) }

    let _: (UnsafeMutableRawPointer?, UnsafePointer<CGDataConsumerCallbacks>) -> CGDataConsumer? = CGDataConsumer.init(info:cbks:)
    let _: (CFURL) -> CGDataConsumer? = CGDataConsumer.init(url:)
    let _: () -> CFTypeID = { CGDataConsumer.typeID }
    r.record("compiles", true)
}
