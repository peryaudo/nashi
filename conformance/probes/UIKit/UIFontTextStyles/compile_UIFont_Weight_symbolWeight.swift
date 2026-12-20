// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_Weight_symbolWeight(_ r: Recorder) {
    let _: (UIFont.Weight) -> UIImage.SymbolWeight = { $0.symbolWeight() }
    r.record("compiled", true)
}
