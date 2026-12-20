// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_heicData(_ r: Recorder) {
    let _: (UIImage) -> Data? = { $0.heicData() }
    r.record("compiles", true)
}
