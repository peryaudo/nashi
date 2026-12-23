// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_constant_symbolic_typeface(_ r: Recorder) {
    let values: [(String, UIFontDescriptor.SymbolicTraits)] = [
        ("italic", .traitItalic), ("bold", .traitBold), ("expanded", .traitExpanded), ("condensed", .traitCondensed),
        ("monoSpace", .traitMonoSpace), ("vertical", .traitVertical), ("uiOptimized", .traitUIOptimized),
        ("tightLeading", .traitTightLeading), ("looseLeading", .traitLooseLeading), ("classMask", .classMask)]
    for (label, value) in values { r.record(label, value.rawValue) }
}
