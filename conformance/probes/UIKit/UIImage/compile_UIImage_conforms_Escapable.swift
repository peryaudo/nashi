// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_conforms_Escapable(_ r: Recorder) {
    func require<T: Escapable>(_: T.Type) {}
    require(UIImage.self)
    r.record("compiles", true)
}
