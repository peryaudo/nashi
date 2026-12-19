// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_dataProvider(_ r: Recorder) {
    let _: (CGImage) -> CGDataProvider? = { $0.dataProvider }
    r.record("compiles", true)
}
