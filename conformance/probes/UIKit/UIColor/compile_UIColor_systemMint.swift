// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_systemMint(_ r: Recorder) {
    let _: () -> UIColor = { UIColor.systemMint }
    r.record("compiled", true)
}
