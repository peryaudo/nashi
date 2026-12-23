// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontMetrics_compile_UIFontMetrics_conforms_Hashable(_ r: Recorder) {
    func require<T: Hashable>(_ type: T.Type) {}
    require(UIFontMetrics.self)
    r.record("compiled", true)
}
