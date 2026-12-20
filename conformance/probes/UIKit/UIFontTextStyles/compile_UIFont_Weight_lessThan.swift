// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_Weight_lessThan(_ r: Recorder) {
    let _: (UIFont.Weight, UIFont.Weight) -> Bool = { $0 < $1 }
    r.record("compiled", true)
}
