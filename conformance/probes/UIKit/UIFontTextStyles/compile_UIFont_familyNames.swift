// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_familyNames(_ r: Recorder) {
    let _: () -> [String] = { UIFont.familyNames }
    r.record("compiled", true)
}
