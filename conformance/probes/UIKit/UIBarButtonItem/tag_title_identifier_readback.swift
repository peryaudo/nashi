// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_tag_title_identifier_readback(_ r: Recorder) {
    let item = UIBarButtonItem()
    for (name, value) in [("negative", -3), ("large", Int.max)] {
        item.tag = value
        r.record(name, item.tag == value)
    }
    item.title = "A"
    r.record("title", item.title)
    item.title = nil
    r.record("titleNil", item.title)
    item.identifier = "compose"
    r.record("identifier", item.identifier)
    item.identifier = ""
    r.record("emptyIdentifier", item.identifier)
    item.identifier = nil
    r.record("noIdentifier", item.identifier)
}
