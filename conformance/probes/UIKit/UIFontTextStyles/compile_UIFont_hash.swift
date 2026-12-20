// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_hash(_ r: Recorder) {
    let _: (UIFont) -> Int = { $0.hash }
    r.record("compiled", true)
}
