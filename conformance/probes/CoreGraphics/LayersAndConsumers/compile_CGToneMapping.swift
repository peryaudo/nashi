// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_compile_CGToneMapping(_ r: Recorder) {
    if #available(iOS 18.0, macOS 15.0, *) {
        func hashable<T: Hashable>(_: T.Type) {}
        hashable(CGToneMapping.self)
        let _: (CGToneMapping, CGToneMapping) -> Bool = (==)
        let _: KeyPath<CGToneMapping, Int> = \CGToneMapping.hashValue
        let _: (CGToneMapping, inout Hasher) -> Void = { $0.hash(into: &$1) }
        func bitwise<T: BitwiseCopyable>(_: T.Type) {}
        func sendable<T: Sendable>(_: T.Type) {}
        bitwise(CGToneMapping.self)
        sendable(CGToneMapping.self)
        let _: (UInt32) -> CGToneMapping? = CGToneMapping.init(rawValue:)
        let _: KeyPath<CGToneMapping, UInt32> = \CGToneMapping.rawValue
        func rawRepresentable<T: RawRepresentable>(_: T.Type) where T.RawValue == UInt32 {}
        rawRepresentable(CGToneMapping.self)
        let _: CGToneMapping = CGToneMapping.`default`
        let _: CGToneMapping = CGToneMapping.imageSpecificLumaScaling
        let _: CGToneMapping = CGToneMapping.referenceWhiteBased
        let _: CGToneMapping = CGToneMapping.ituRecommended
        let _: CGToneMapping = CGToneMapping.exrGamma
        let _: CGToneMapping = CGToneMapping.none
    }
    r.record("compiles", true)
}
