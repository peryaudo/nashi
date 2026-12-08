// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_init_non_ascii(_ r: Recorder) {
    let item = NSURLQueryItem(name: "\u{E9}", value: "\u{FC} x")
    r.record("name", item.name)
    r.record("value", item.value)
}
