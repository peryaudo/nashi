// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Image_equal(_ r: Recorder) {
    let reference: (Image, Image) -> Bool = Image.==
    _ = reference
    r.record("compiles", true)
}
