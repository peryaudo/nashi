// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_Weight_heavy(_ r: Recorder) {
    let _: () -> UIFont.Weight = { UIFont.Weight.heavy }
    r.record("compiled", true)
}
