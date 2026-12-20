// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_supportsSecureCoding(_ r: Recorder) {
    let _: () -> Bool = { UIFont.supportsSecureCoding }
    r.record("compiled", true)
}
