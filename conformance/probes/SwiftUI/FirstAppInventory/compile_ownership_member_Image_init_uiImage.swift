// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit
import UIKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_Image_init_uiImage(_ r: Recorder) {
    let reference = { (image: UIKit.UIImage) in SwiftUI.Image(uiImage: image) }
    _ = reference
    r.record("compiles", true)
}
