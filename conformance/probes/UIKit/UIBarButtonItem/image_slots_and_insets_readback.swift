// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_image_slots_and_insets_readback(_ r: Recorder) {
    let item: UIBarItem = UIBarButtonItem()
    let pictures = [UIImage(), UIImage(), UIImage()]
    item.image = pictures[0]
    item.landscapeImagePhone = pictures[1]
    item.largeContentSizeImage = pictures[2]
    r.record("same", [item.image === pictures[0], item.landscapeImagePhone === pictures[1], item.largeContentSizeImage === pictures[2]])
    item.imageInsets = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    item.landscapeImagePhoneInsets = UIEdgeInsets(top: -5, left: 0.25, bottom: 7, right: -8)
    item.largeContentSizeImageInsets = UIEdgeInsets(top: 9, left: 10, bottom: 11, right: 12)
    for (name, i) in [("insets", item.imageInsets), ("landscape", item.landscapeImagePhoneInsets), ("large", item.largeContentSizeImageInsets)] {
        r.record(name, [i.top, i.left, i.bottom, i.right])
    }
}
