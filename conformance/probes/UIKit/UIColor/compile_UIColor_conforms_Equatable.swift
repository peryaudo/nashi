// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_conforms_Equatable(_ r: Recorder) {
    func require<T: Equatable>(_ type: T.Type) {}
    require(UIColor.self)
    r.record("compiled", true)
}
