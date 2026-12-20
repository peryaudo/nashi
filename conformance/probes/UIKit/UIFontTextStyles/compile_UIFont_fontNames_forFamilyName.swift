// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_fontNames_forFamilyName(_ r: Recorder) {
    let _: (String) -> [String] = UIFont.fontNames(forFamilyName:)
    r.record("compiled", true)
}
