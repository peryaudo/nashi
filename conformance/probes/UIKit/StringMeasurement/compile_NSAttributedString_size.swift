// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_StringMeasurement_compile_NSAttributedString_size(_ r: Recorder) {
    let _: (NSAttributedString) -> CGSize = { $0.size() }
    r.record("compiled", true)
}
