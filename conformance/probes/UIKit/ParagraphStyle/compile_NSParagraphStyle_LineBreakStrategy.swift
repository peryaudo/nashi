// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSParagraphStyle_LineBreakStrategy(_ r: Recorder) {
    func requireBitwiseCopyable<T: BitwiseCopyable>(_ type: T.Type) {}
    requireBitwiseCopyable(NSParagraphStyle.LineBreakStrategy.self)
    func requireEquatable<T: Equatable>(_ type: T.Type) {}
    requireEquatable(NSParagraphStyle.LineBreakStrategy.self)
    func requireExpressibleByArrayLiteral<T: ExpressibleByArrayLiteral>(_ type: T.Type) {}
    requireExpressibleByArrayLiteral(NSParagraphStyle.LineBreakStrategy.self)
    func requireOptionSet<T: OptionSet>(_ type: T.Type) {}
    requireOptionSet(NSParagraphStyle.LineBreakStrategy.self)
    func requireRawRepresentable<T: RawRepresentable>(_ type: T.Type) {}
    requireRawRepresentable(NSParagraphStyle.LineBreakStrategy.self)
    func requireSendable<T: Sendable>(_ type: T.Type) {}
    requireSendable(NSParagraphStyle.LineBreakStrategy.self)
    func requireSendableMetatype<T: SendableMetatype>(_ type: T.Type) {}
    requireSendableMetatype(NSParagraphStyle.LineBreakStrategy.self)
    func requireSetAlgebra<T: SetAlgebra>(_ type: T.Type) {}
    requireSetAlgebra(NSParagraphStyle.LineBreakStrategy.self)
    let _: [NSParagraphStyle.LineBreakStrategy] = [.pushOut, .hangulWordPriority, .standard]
    let _: (UInt) -> NSParagraphStyle.LineBreakStrategy = { NSParagraphStyle.LineBreakStrategy(rawValue: $0) }
    let _: (NSParagraphStyle.LineBreakStrategy) -> UInt = { $0.rawValue }
    r.record("compiled", true)
}
