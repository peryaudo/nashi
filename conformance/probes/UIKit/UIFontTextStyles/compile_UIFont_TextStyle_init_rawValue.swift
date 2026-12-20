// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_TextStyle_init_rawValue(_ r: Recorder) {
    let _: (String) -> UIFont.TextStyle = UIFont.TextStyle.init(rawValue:)
    r.record("compiled", true)
}
