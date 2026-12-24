// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
func probe_SwiftUI_CustomFonts_system_font_value_equality(_ r: Recorder) {
    let base = Font.system(size: 17)
    r.record("nilWeight", base == Font.system(size: 17, weight: nil))
    r.record("regularWeight", base == Font.system(size: 17, weight: .regular))
    r.record("nilDesign", base == Font.system(size: 17, design: nil))
    r.record("defaultDesign", base == Font.system(size: 17, design: .default))
    r.record("italicDiffers", base == base.italic())
    r.record("digitDiffers", base == base.monospacedDigit())
    r.record("italicDigitOrder", base.italic().monospacedDigit() == base.monospacedDigit().italic())
    r.record("boldItalicOrder", base.bold().italic() == base.italic().bold())
    r.record("italicTwice", base.italic().italic() == base.italic())
    r.record("italicHash", base.italic().hashValue == Font.system(size: 17).italic().hashValue)
}
