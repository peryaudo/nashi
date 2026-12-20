// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_TextStyle_footnote(_ r: Recorder) {
    let _: () -> UIFont.TextStyle = { UIFont.TextStyle.footnote }
    r.record("compiled", true)
}
