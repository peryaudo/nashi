// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_compile_UIFontDescriptor_AttributeName(_ r: Recorder) {
    func equatable<T: Equatable>(_ type: T.AttributeNameype) {}
    func hashable<T: Hashable>(_ type: T.AttributeNameype) {}
    func representable<T: RawRepresentable>(_ type: T.AttributeNameype) {}
    func sendable<T: Sendable>(_ type: T.AttributeNameype) {}
    func metatype<T: SendableMetatype>(_ type: T.AttributeNameype) {}
    equatable(UIFontDescriptor.AttributeName.self)
    hashable(UIFontDescriptor.AttributeName.self)
    representable(UIFontDescriptor.AttributeName.self)
    sendable(UIFontDescriptor.AttributeName.self)
    metatype(UIFontDescriptor.AttributeName.self)
    let _: (String) -> UIFontDescriptor.AttributeName = { UIFontDescriptor.AttributeName(rawValue: $0) }
    let _: (UIFontDescriptor.AttributeName) -> String = { $0.rawValue }
    let _: () -> UIFontDescriptor.AttributeName = { UIFontDescriptor.AttributeName.cascadeList }
    let _: () -> UIFontDescriptor.AttributeName = { UIFontDescriptor.AttributeName.characterSet }
    let _: () -> UIFontDescriptor.AttributeName = { UIFontDescriptor.AttributeName.face }
    let _: () -> UIFontDescriptor.AttributeName = { UIFontDescriptor.AttributeName.family }
    let _: () -> UIFontDescriptor.AttributeName = { UIFontDescriptor.AttributeName.featureSettings }
    let _: () -> UIFontDescriptor.AttributeName = { UIFontDescriptor.AttributeName.fixedAdvance }
    let _: () -> UIFontDescriptor.AttributeName = { UIFontDescriptor.AttributeName.matrix }
    let _: () -> UIFontDescriptor.AttributeName = { UIFontDescriptor.AttributeName.name }
    let _: () -> UIFontDescriptor.AttributeName = { UIFontDescriptor.AttributeName.size }
    let _: () -> UIFontDescriptor.AttributeName = { UIFontDescriptor.AttributeName.textStyle }
    let _: () -> UIFontDescriptor.AttributeName = { UIFontDescriptor.AttributeName.traits }
    let _: () -> UIFontDescriptor.AttributeName = { UIFontDescriptor.AttributeName.visibleName }
    r.record("compiled", true)
}
