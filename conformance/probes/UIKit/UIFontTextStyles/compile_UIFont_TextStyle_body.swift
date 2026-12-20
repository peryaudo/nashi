// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_TextStyle_body(_ r: Recorder) {
    let _: () -> UIFont.TextStyle = { UIFont.TextStyle.body }
    r.record("compiled", true)
}
