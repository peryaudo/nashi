// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_init(_ r: Recorder) {
    let item = NSURLQueryItem(name: "n", value: "v")
    r.record("name", item.name)
    r.record("value", item.value)
}
