// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_Weight_semibold(_ r: Recorder) {
    let _: () -> UIFont.Weight = { UIFont.Weight.semibold }
    r.record("compiled", true)
}
