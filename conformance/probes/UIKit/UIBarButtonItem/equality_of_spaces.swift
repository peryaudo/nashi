// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_equality_of_spaces(_ r: Recorder) {
    r.record("flexible", UIBarButtonItem.flexibleSpace() == UIBarButtonItem.flexibleSpace())
    r.record("fixed", UIBarButtonItem.fixedSpace(5) == UIBarButtonItem.fixedSpace(5))
    let set: Set<UIBarButtonItem> = [UIBarButtonItem(), UIBarButtonItem(), UIBarButtonItem.flexibleSpace()]
    r.record("setCount", set.count)
}
