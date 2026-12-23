// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_StringMeasurement_compile_NSStringDrawingOptions_usesLineFragmentOrigin(_ r: Recorder) {
    let _: () -> NSStringDrawingOptions = { NSStringDrawingOptions.usesLineFragmentOrigin }
    r.record("compiled", true)
}
