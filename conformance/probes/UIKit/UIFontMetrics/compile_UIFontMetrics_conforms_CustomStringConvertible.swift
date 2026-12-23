// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontMetrics_compile_UIFontMetrics_conforms_CustomStringConvertible(_ r: Recorder) {
    func require<T: CustomStringConvertible>(_ type: T.Type) {}
    require(UIFontMetrics.self)
    r.record("compiled", true)
}
