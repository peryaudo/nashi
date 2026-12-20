// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_Weight_conforms_Escapable(_ r: Recorder) {
    func require<T: Escapable>(_ type: T.Type) {}
    require(UIFont.Weight.self)
    r.record("compiled", true)
}
