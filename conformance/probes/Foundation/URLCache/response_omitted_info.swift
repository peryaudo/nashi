// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_response_omitted_info(_ r: Recorder) {
    let url = URL(string: "https://example.invalid/item")!
    let data = Data(repeating: 42, count: 5)
    let metadata = URLResponse(url: url, mimeType: "text/plain", expectedContentLength: data.count, textEncodingName: nil)
    let entry = CachedURLResponse(response: metadata, data: data, storagePolicy: .allowedInMemoryOnly)
    r.record("sameResponse", entry.response === metadata)
    r.record("urlMatches", entry.response.url == url)
    r.record("dataMatches", entry.data == data)
    r.record("policy", entry.storagePolicy.rawValue)
    r.record("nilInfo", entry.userInfo == nil)
    r.record("infoCount", entry.userInfo?.count as Any)
    r.record("label", entry.userInfo?["label"] as? String as Any)
    r.record("count", entry.userInfo?["count"] as? Int as Any)
}
