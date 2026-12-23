// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_compile_UIFontDescriptor_FeatureKey(_ r: Recorder) {
    func equatable<T: Equatable>(_ type: T.FeatureKeyype) {}
    func hashable<T: Hashable>(_ type: T.FeatureKeyype) {}
    func representable<T: RawRepresentable>(_ type: T.FeatureKeyype) {}
    func sendable<T: Sendable>(_ type: T.FeatureKeyype) {}
    func metatype<T: SendableMetatype>(_ type: T.FeatureKeyype) {}
    equatable(UIFontDescriptor.FeatureKey.self)
    hashable(UIFontDescriptor.FeatureKey.self)
    representable(UIFontDescriptor.FeatureKey.self)
    sendable(UIFontDescriptor.FeatureKey.self)
    metatype(UIFontDescriptor.FeatureKey.self)
    let _: (String) -> UIFontDescriptor.FeatureKey = { UIFontDescriptor.FeatureKey(rawValue: $0) }
    let _: (UIFontDescriptor.FeatureKey) -> String = { $0.rawValue }
    let _: (String) -> UIFontDescriptor.FeatureKey = { UIFontDescriptor.FeatureKey($0) }
    let _: () -> UIFontDescriptor.FeatureKey = { UIFontDescriptor.FeatureKey.type }
    let _: () -> UIFontDescriptor.FeatureKey = { UIFontDescriptor.FeatureKey.selector }
    let _: () -> UIFontDescriptor.FeatureKey = { UIFontDescriptor.FeatureKey.featureIdentifier }
    let _: () -> UIFontDescriptor.FeatureKey = { UIFontDescriptor.FeatureKey.typeIdentifier }
    r.record("compiled", true)
}
