// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsImageRendererFormat_Range_init_rawValue(_ r: Recorder) {
    let call: (Int) -> UIGraphicsImageRendererFormat.Range? = { UIGraphicsImageRendererFormat.Range(rawValue: $0) }
    _ = call
    r.record("compiles", true)
}
