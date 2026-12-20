// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_type_UIFont_Width(_ r: Recorder) {
    let _: UIFont.Width.Type = UIFont.Width.self
    r.record("compiled", true)
}
