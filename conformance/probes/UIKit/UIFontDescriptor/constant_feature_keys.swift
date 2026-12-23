// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_constant_feature_keys(_ r: Recorder) {
    r.record("type", UIFontDescriptor.FeatureKey.type.rawValue)
    r.record("selector", UIFontDescriptor.FeatureKey.selector.rawValue)
    r.record("featureIdentifier", UIFontDescriptor.FeatureKey.featureIdentifier.rawValue)
    r.record("typeIdentifier", UIFontDescriptor.FeatureKey.typeIdentifier.rawValue)
    r.record("typeIsFeatureIdentifier", UIFontDescriptor.FeatureKey.type == .featureIdentifier)
    r.record("selectorIsTypeIdentifier", UIFontDescriptor.FeatureKey.selector == .typeIdentifier)
}
