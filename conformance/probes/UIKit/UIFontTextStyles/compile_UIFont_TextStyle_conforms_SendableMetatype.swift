// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_TextStyle_conforms_SendableMetatype(_ r: Recorder) {
    func require<T: SendableMetatype>(_ type: T.Type) {}
    require(UIFont.TextStyle.self)
    r.record("compiled", true)
}
