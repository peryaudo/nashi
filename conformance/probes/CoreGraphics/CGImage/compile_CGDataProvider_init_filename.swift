// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProvider_init_filename(_ r: Recorder) {
    let _: (UnsafePointer<CChar>) -> CGDataProvider? = { a0 in CGDataProvider(filename: a0) }
    r.record("compiles", true)
}
