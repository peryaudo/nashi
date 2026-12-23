// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_walnut_estuary_drum(_ r: Recorder) {
    let item = UIBarButtonItem()
    item.imageInsets = UIEdgeInsets(top: 0.5, left: -1.5, bottom: 100, right: 0)
    item.largeContentSizeImageInsets = UIEdgeInsets(top: -4, left: 4, bottom: -4, right: 4)
    let picture = UIImage()
    item.largeContentSizeImage = picture
    item.possibleTitles = ["Stop", "Start", "Stop"]
    item.tag = 9001
    for (name, i) in [("image", item.imageInsets), ("landscape", item.landscapeImagePhoneInsets), ("large", item.largeContentSizeImageInsets)] {
        r.record(name, [i.top, i.left, i.bottom, i.right])
    }
    r.record("picture", item.largeContentSizeImage === picture)
    r.record("titles", item.possibleTitles.map { $0.sorted() })
    r.record("tag", item.tag)
}
