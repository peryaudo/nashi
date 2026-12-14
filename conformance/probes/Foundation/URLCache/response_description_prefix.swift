// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_response_description_prefix(_ r: Recorder) {
    let url = URL(string: "https://example.invalid/item")!
    let data = Data([1, 2, 3])
    let metadata = URLResponse(url: url, mimeType: "text/plain", expectedContentLength: data.count, textEncodingName: "utf-8")

    let entry = CachedURLResponse(response: metadata, data: data)
    r.record("classPrefix", entry.description.hasPrefix("<CachedURLResponse") || entry.description.hasPrefix("<NSCachedURLResponse"))
}
