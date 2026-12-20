// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_Weight_black(_ r: Recorder) {
    let _: () -> UIFont.Weight = { UIFont.Weight.black }
    r.record("compiled", true)
}
