// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_TextStyle_conforms_Hashable(_ r: Recorder) {
    func require<T: Hashable>(_ type: T.Type) {}
    require(UIFont.TextStyle.self)
    r.record("compiled", true)
}
