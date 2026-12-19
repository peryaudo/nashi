// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_ownership_function_UIImageWriteToSavedPhotosAlbum(_ r: Recorder) {
    let reference = UIKit.UIImageWriteToSavedPhotosAlbum
    _ = reference
    r.record("compiles", true)
}
