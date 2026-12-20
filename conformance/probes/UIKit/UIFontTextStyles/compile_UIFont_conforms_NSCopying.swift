// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_conforms_NSCopying(_ r: Recorder) {
    func require<T: NSCopying>(_ type: T.Type) {}
    require(UIFont.self)
    r.record("compiled", true)
}
