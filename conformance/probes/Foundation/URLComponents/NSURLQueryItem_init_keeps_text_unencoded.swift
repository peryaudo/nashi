// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_init_keeps_text_unencoded(_ r: Recorder) {
    let item = NSURLQueryItem(name: "a b&c=", value: "%41+\u{E9}")
    r.record("name", item.name)
    r.record("value", item.value)
}
