// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProvider_init_url(_ r: Recorder) {
    let _: (CFURL) -> CGDataProvider? = { a0 in CGDataProvider(url: a0) }
    r.record("compiles", true)
}
