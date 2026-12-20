// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_Width_conforms_RawRepresentable(_ r: Recorder) {
    func require<T: RawRepresentable>(_ type: T.Type) {}
    require(UIFont.Width.self)
    r.record("compiled", true)
}
