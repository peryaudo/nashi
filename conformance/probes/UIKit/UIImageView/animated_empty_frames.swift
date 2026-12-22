// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_animated_empty_frames(_ r: Recorder) {
    let image = UIImage.animatedImage(with: [], duration: 1)
    r.record("nil", image == nil)
    if let image {
        r.record("duration", image.duration)
        r.record("count", image.images?.count ?? -1)
        r.record("cgImageNil", image.cgImage == nil)
        r.record("size", [Double(image.size.width), Double(image.size.height)])
    }
}
