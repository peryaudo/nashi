// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_Width_condensed(_ r: Recorder) {
    let _: () -> UIFont.Width = { UIFont.Width.condensed }
    r.record("compiled", true)
}
