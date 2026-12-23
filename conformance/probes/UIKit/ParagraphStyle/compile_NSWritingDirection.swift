// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSWritingDirection(_ r: Recorder) {
    func requireBitwiseCopyable<T: BitwiseCopyable>(_ type: T.Type) {}
    requireBitwiseCopyable(NSWritingDirection.self)
    func requireEquatable<T: Equatable>(_ type: T.Type) {}
    requireEquatable(NSWritingDirection.self)
    func requireHashable<T: Hashable>(_ type: T.Type) {}
    requireHashable(NSWritingDirection.self)
    func requireRawRepresentable<T: RawRepresentable>(_ type: T.Type) {}
    requireRawRepresentable(NSWritingDirection.self)
    func requireSendable<T: Sendable>(_ type: T.Type) {}
    requireSendable(NSWritingDirection.self)
    func requireSendableMetatype<T: SendableMetatype>(_ type: T.Type) {}
    requireSendableMetatype(NSWritingDirection.self)
    let _: [NSWritingDirection] = [.natural, .leftToRight, .rightToLeft]
    let _: (Int) -> NSWritingDirection? = { NSWritingDirection(rawValue: $0) }
    let _: (NSWritingDirection) -> Int = { $0.rawValue }
    r.record("compiled", true)
}
