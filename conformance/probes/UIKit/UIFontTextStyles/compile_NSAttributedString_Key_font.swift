// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_NSAttributedString_Key_font(_ r: Recorder) {
    let _: () -> NSAttributedString.Key = { NSAttributedString.Key.font }
    r.record("compiled", true)
}
