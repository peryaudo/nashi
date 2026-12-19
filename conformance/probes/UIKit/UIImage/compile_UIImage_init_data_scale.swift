// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_init_data_scale(_ r: Recorder) {
    let _: (Data, CGFloat) -> UIImage? = { UIImage(data: $0, scale: $1) }
    r.record("compiles", true)
}
