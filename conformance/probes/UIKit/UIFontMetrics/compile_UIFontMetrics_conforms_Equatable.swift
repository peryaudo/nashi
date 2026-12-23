// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontMetrics_compile_UIFontMetrics_conforms_Equatable(_ r: Recorder) {
    func require<T: Equatable>(_ type: T.Type) {}
    require(UIFontMetrics.self)
    r.record("compiled", true)
}
