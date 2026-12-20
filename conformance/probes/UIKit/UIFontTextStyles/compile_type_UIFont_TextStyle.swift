// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_type_UIFont_TextStyle(_ r: Recorder) {
    let _: UIFont.TextStyle.Type = UIFont.TextStyle.self
    r.record("compiled", true)
}
