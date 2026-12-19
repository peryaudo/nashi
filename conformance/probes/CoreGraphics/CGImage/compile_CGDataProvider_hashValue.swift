// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProvider_hashValue(_ r: Recorder) {
    let _: (CGDataProvider) -> Int = { $0.hashValue }
    r.record("compiles", true)
}
