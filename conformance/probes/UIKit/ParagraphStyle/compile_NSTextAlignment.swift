// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSTextAlignment(_ r: Recorder) {
    func requireBitwiseCopyable<T: BitwiseCopyable>(_ type: T.Type) {}
    requireBitwiseCopyable(NSTextAlignment.self)
    func requireEquatable<T: Equatable>(_ type: T.Type) {}
    requireEquatable(NSTextAlignment.self)
    func requireHashable<T: Hashable>(_ type: T.Type) {}
    requireHashable(NSTextAlignment.self)
    func requireRawRepresentable<T: RawRepresentable>(_ type: T.Type) {}
    requireRawRepresentable(NSTextAlignment.self)
    func requireSendable<T: Sendable>(_ type: T.Type) {}
    requireSendable(NSTextAlignment.self)
    func requireSendableMetatype<T: SendableMetatype>(_ type: T.Type) {}
    requireSendableMetatype(NSTextAlignment.self)
    let _: [NSTextAlignment] = [.left, .center, .right, .justified, .natural]
    let _: (Int) -> NSTextAlignment? = { NSTextAlignment(rawValue: $0) }
    let _: (NSTextAlignment) -> Int = { $0.rawValue }
    r.record("compiled", true)
}
