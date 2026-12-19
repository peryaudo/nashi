// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_init_data(_ r: Recorder) {
    let _: (Data) -> UIImage? = { UIImage(data: $0) }
    r.record("compiles", true)
}
