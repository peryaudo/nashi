// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_compile_UIFontDescriptor_TraitKey(_ r: Recorder) {
    func equatable<T: Equatable>(_ type: T.TraitKeyype) {}
    func hashable<T: Hashable>(_ type: T.TraitKeyype) {}
    func representable<T: RawRepresentable>(_ type: T.TraitKeyype) {}
    func sendable<T: Sendable>(_ type: T.TraitKeyype) {}
    func metatype<T: SendableMetatype>(_ type: T.TraitKeyype) {}
    equatable(UIFontDescriptor.TraitKey.self)
    hashable(UIFontDescriptor.TraitKey.self)
    representable(UIFontDescriptor.TraitKey.self)
    sendable(UIFontDescriptor.TraitKey.self)
    metatype(UIFontDescriptor.TraitKey.self)
    let _: (String) -> UIFontDescriptor.TraitKey = { UIFontDescriptor.TraitKey(rawValue: $0) }
    let _: (UIFontDescriptor.TraitKey) -> String = { $0.rawValue }
    let _: () -> UIFontDescriptor.TraitKey = { UIFontDescriptor.TraitKey.slant }
    let _: () -> UIFontDescriptor.TraitKey = { UIFontDescriptor.TraitKey.symbolic }
    let _: () -> UIFontDescriptor.TraitKey = { UIFontDescriptor.TraitKey.weight }
    let _: () -> UIFontDescriptor.TraitKey = { UIFontDescriptor.TraitKey.width }
    r.record("compiled", true)
}
