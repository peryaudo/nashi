// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_compile_UIFontDescriptor_SystemDesign(_ r: Recorder) {
    func equatable<T: Equatable>(_ type: T.Type) {}
    func hashable<T: Hashable>(_ type: T.Type) {}
    func representable<T: RawRepresentable>(_ type: T.Type) {}
    func sendable<T: Sendable>(_ type: T.Type) {}
    func metatype<T: SendableMetatype>(_ type: T.Type) {}
    equatable(UIFontDescriptor.SystemDesign.self)
    hashable(UIFontDescriptor.SystemDesign.self)
    representable(UIFontDescriptor.SystemDesign.self)
    sendable(UIFontDescriptor.SystemDesign.self)
    metatype(UIFontDescriptor.SystemDesign.self)
    let _: (String) -> UIFontDescriptor.SystemDesign = { UIFontDescriptor.SystemDesign(rawValue: $0) }
    let _: (UIFontDescriptor.SystemDesign) -> String = { $0.rawValue }
    let _: () -> UIFontDescriptor.SystemDesign = { UIFontDescriptor.SystemDesign.`default` }
    let _: () -> UIFontDescriptor.SystemDesign = { UIFontDescriptor.SystemDesign.rounded }
    let _: () -> UIFontDescriptor.SystemDesign = { UIFontDescriptor.SystemDesign.monospaced }
    let _: () -> UIFontDescriptor.SystemDesign = { UIFontDescriptor.SystemDesign.serif }
    r.record("compiled", true)
}
