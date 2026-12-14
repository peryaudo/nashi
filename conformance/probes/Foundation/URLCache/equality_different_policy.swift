// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_equality_different_policy(_ r: Recorder) {
    let url = URL(string: "https://example.invalid/item")!
    let data = Data([1, 2, 3])
    let metadata = URLResponse(url: url, mimeType: "text/plain", expectedContentLength: data.count, textEncodingName: "utf-8")

    let left = CachedURLResponse(response: metadata, data: data, userInfo: ["label": "first"], storagePolicy: .allowed)
    let right = CachedURLResponse(response: metadata, data: data, userInfo: ["label": "first"], storagePolicy: .notAllowed)
    r.record("equal", left == right)
    r.record("hashesEqual", left.hashValue == right.hashValue)
}
