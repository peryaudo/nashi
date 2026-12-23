// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_key_feature_unlabeled_init(_ r: Recorder) {
    let unlabeled = UIFontDescriptor.FeatureKey("NashiUnknown")
    r.record("rawValue", unlabeled.rawValue)
    r.record("equalsLabeled", unlabeled == UIFontDescriptor.FeatureKey(rawValue: "NashiUnknown"))
    r.record("equalsConstant", UIFontDescriptor.FeatureKey(UIFontDescriptor.FeatureKey.selector.rawValue) == .selector)
}
