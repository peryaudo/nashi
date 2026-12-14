// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_copy_explicit(_ r: Recorder) {
    let url = URL(string: "https://example.invalid/item")!
    let data = Data([1, 2, 3])
    let metadata = URLResponse(url: url, mimeType: "text/plain", expectedContentLength: data.count, textEncodingName: "utf-8")
    let entry = CachedURLResponse(response: metadata, data: data, userInfo: ["label": "sample", "count": 3], storagePolicy: .allowedInMemoryOnly)

    let copy = entry.copy() as? CachedURLResponse
    r.record("sameObject", copy === entry)
    r.record("sameData", copy?.data == data)
    r.record("samePolicy", copy?.storagePolicy == entry.storagePolicy)
}
