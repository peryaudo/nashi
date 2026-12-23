// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSLineBreakMode(_ r: Recorder) {
    func requireBitwiseCopyable<T: BitwiseCopyable>(_ type: T.Type) {}
    requireBitwiseCopyable(NSLineBreakMode.self)
    func requireEquatable<T: Equatable>(_ type: T.Type) {}
    requireEquatable(NSLineBreakMode.self)
    func requireHashable<T: Hashable>(_ type: T.Type) {}
    requireHashable(NSLineBreakMode.self)
    func requireRawRepresentable<T: RawRepresentable>(_ type: T.Type) {}
    requireRawRepresentable(NSLineBreakMode.self)
    func requireSendable<T: Sendable>(_ type: T.Type) {}
    requireSendable(NSLineBreakMode.self)
    func requireSendableMetatype<T: SendableMetatype>(_ type: T.Type) {}
    requireSendableMetatype(NSLineBreakMode.self)
    let _: [NSLineBreakMode] = [.byWordWrapping, .byCharWrapping, .byClipping, .byTruncatingHead, .byTruncatingTail, .byTruncatingMiddle]
    let _: (Int) -> NSLineBreakMode? = { NSLineBreakMode(rawValue: $0) }
    let _: (NSLineBreakMode) -> Int = { $0.rawValue }
    r.record("compiled", true)
}
