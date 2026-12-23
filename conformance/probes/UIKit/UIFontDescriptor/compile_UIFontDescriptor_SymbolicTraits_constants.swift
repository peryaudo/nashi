// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_compile_UIFontDescriptor_SymbolicTraits_constants(_ r: Recorder) {
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.traitExpanded }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.traitCondensed }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.traitMonoSpace }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.traitVertical }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.traitUIOptimized }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.traitTightLeading }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.traitLooseLeading }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.classMask }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.classOldStyleSerifs }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.classTransitionalSerifs }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.classModernSerifs }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.classClarendonSerifs }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.classSlabSerifs }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.classFreeformSerifs }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.classSansSerif }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.classOrnamentals }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.classScripts }
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.classSymbolic }
    r.record("compiled", true)
}
