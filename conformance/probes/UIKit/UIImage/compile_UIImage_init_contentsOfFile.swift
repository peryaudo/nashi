// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_init_contentsOfFile(_ r: Recorder) {
    let _: (String) -> UIImage? = { UIImage(contentsOfFile: $0) }
    r.record("compiles", true)
}
