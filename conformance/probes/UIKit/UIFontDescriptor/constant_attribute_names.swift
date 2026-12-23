// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_constant_attribute_names(_ r: Recorder) {
    let names: [(String, UIFontDescriptor.AttributeName)] = [
        ("cascadeList", .cascadeList), ("characterSet", .characterSet), ("face", .face), ("family", .family),
        ("featureSettings", .featureSettings), ("fixedAdvance", .fixedAdvance), ("matrix", .matrix), ("name", .name),
        ("size", .size), ("textStyle", .textStyle), ("traits", .traits), ("visibleName", .visibleName)]
    for (label, value) in names { r.record(label, value.rawValue) }
}
