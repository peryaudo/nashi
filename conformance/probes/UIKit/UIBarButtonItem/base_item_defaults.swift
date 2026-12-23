// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_base_item_defaults(_ r: Recorder) {
    let item = UIBarItem()
    for name in ["title", "setTitle:", "image", "setImage:", "landscapeImagePhone", "setLandscapeImagePhone:",
                 "largeContentSizeImage", "setLargeContentSizeImage:", "imageInsets", "setImageInsets:",
                 "landscapeImagePhoneInsets", "setLandscapeImagePhoneInsets:", "largeContentSizeImageInsets",
                 "setLargeContentSizeImageInsets:", "isEnabled", "setEnabled:", "tag", "setTag:"] {
        r.record(name, item.responds(to: NSSelectorFromString(name)))
    }
}
