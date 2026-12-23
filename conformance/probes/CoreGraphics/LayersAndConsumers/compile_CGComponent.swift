// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_compile_CGComponent(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        func hashable<T: Hashable>(_: T.Type) {}
        hashable(CGComponent.self)
        let _: (CGComponent, CGComponent) -> Bool = (==)
        let _: KeyPath<CGComponent, Int> = \CGComponent.hashValue
        let _: (CGComponent, inout Hasher) -> Void = { $0.hash(into: &$1) }
        func bitwise<T: BitwiseCopyable>(_: T.Type) {}
        func sendable<T: Sendable>(_: T.Type) {}
        bitwise(CGComponent.self)
        sendable(CGComponent.self)
        let _: (UInt32) -> CGComponent? = CGComponent.init(rawValue:)
        let _: KeyPath<CGComponent, UInt32> = \CGComponent.rawValue
        func rawRepresentable<T: RawRepresentable>(_: T.Type) where T.RawValue == UInt32 {}
        rawRepresentable(CGComponent.self)
        let _: CGComponent = CGComponent.unknown
        let _: CGComponent = CGComponent.integer8Bit
        let _: CGComponent = CGComponent.integer10Bit
        let _: CGComponent = CGComponent.integer16Bit
        let _: CGComponent = CGComponent.integer32Bit
        let _: CGComponent = CGComponent.float16Bit
        let _: CGComponent = CGComponent.float32Bit
    }
    r.record("compiles", true)
}
