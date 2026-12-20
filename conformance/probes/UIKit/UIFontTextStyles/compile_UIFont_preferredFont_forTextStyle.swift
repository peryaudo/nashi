// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_preferredFont_forTextStyle(_ r: Recorder) {
    let _: (UIFont.TextStyle) -> UIFont = UIFont.preferredFont(forTextStyle:)
    r.record("compiled", true)
}
