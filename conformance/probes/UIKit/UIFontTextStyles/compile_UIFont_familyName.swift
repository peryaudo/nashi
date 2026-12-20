// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_familyName(_ r: Recorder) {
    let _: (UIFont) -> String = { $0.familyName }
    r.record("compiled", true)
}
