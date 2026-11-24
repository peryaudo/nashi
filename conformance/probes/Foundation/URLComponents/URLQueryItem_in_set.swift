// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_in_set(_ r: Recorder) {
    let items: Set<URLQueryItem> = [URLQueryItem(name: "n", value: "v"), URLQueryItem(name: "n", value: "v"), URLQueryItem(name: "n", value: nil)]
    r.record("count", items.count)
}
