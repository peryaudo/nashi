// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_Weight_ultraLight(_ r: Recorder) {
    let _: () -> UIFont.Weight = { UIFont.Weight.ultraLight }
    r.record("compiled", true)
}
