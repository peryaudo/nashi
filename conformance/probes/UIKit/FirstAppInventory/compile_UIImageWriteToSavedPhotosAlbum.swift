// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIImageWriteToSavedPhotosAlbum(_ r: Recorder) {
    let reference = { (image: UIImage, target: Any?, selector: Selector?, context: UnsafeMutableRawPointer?) -> Void in
        UIImageWriteToSavedPhotosAlbum(image, target, selector, context)
    }
    _ = reference
    r.record("compiles", true)
}
