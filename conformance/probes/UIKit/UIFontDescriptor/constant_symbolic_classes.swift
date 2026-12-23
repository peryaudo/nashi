// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_constant_symbolic_classes(_ r: Recorder) {
    let values: [(String, UIFontDescriptor.SymbolicTraits)] = [
        ("oldStyleSerifs", .classOldStyleSerifs), ("transitionalSerifs", .classTransitionalSerifs),
        ("modernSerifs", .classModernSerifs), ("clarendonSerifs", .classClarendonSerifs),
        ("slabSerifs", .classSlabSerifs), ("freeformSerifs", .classFreeformSerifs), ("sansSerif", .classSansSerif),
        ("ornamentals", .classOrnamentals), ("scripts", .classScripts), ("symbolic", .classSymbolic)]
    for (label, value) in values { r.record(label, value.rawValue) }
}
