// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_compile_NSUnderlineStyle_conformances(_ r: Recorder) {
    func requireBitwiseCopyable<T: BitwiseCopyable>(_ type: T.Type) {}
    requireBitwiseCopyable(NSUnderlineStyle.self)
    func requireEquatable<T: Equatable>(_ type: T.Type) {}
    requireEquatable(NSUnderlineStyle.self)
    func requireExpressibleByArrayLiteral<T: ExpressibleByArrayLiteral>(_ type: T.Type) {}
    requireExpressibleByArrayLiteral(NSUnderlineStyle.self)
    func requireHashable<T: Hashable>(_ type: T.Type) {}
    requireHashable(NSUnderlineStyle.self)
    func requireOptionSet<T: OptionSet>(_ type: T.Type) {}
    requireOptionSet(NSUnderlineStyle.self)
    func requireRawRepresentable<T: RawRepresentable>(_ type: T.Type) {}
    requireRawRepresentable(NSUnderlineStyle.self)
    func requireSendable<T: Sendable>(_ type: T.Type) {}
    requireSendable(NSUnderlineStyle.self)
    func requireSendableMetatype<T: SendableMetatype>(_ type: T.Type) {}
    requireSendableMetatype(NSUnderlineStyle.self)
    func requireSetAlgebra<T: SetAlgebra>(_ type: T.Type) {}
    requireSetAlgebra(NSUnderlineStyle.self)
    r.record("compiled", true)
}
