// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_coding_variant(_ r: Recorder) {
    let url = URL(string: "https://example.invalid/item")!
    let data = Data([1, 2, 3])
    let metadata = URLResponse(url: url, mimeType: "text/plain", expectedContentLength: data.count, textEncodingName: "utf-8")
    let entry = CachedURLResponse(response: metadata, data: data, userInfo: ["label": "variant", "count": 9], storagePolicy: .allowedInMemoryOnly)

    r.record("supportsSecureCoding", CachedURLResponse.supportsSecureCoding)
    do {
        let archive = try NSKeyedArchiver.archivedData(withRootObject: entry, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: CachedURLResponse.self, from: archive)
        r.record("decoded", decoded != nil)
        r.record("sameURL", decoded?.response.url == metadata.url)
        r.record("sameMIMEType", decoded?.response.mimeType == metadata.mimeType)
        r.record("sameData", decoded?.data == data)
        r.record("samePolicy", decoded?.storagePolicy == entry.storagePolicy)
        r.record("nilInfo", decoded?.userInfo == nil)
        r.record("infoCount", decoded?.userInfo?.count as Any)
        r.record("label", decoded?.userInfo?["label"] as? String as Any)
        r.record("count", decoded?.userInfo?["count"] as? Int as Any)
    } catch {
        let error = error as NSError
        r.record("errorDomain", error.domain)
        r.record("errorCode", error.code)
    }
}
