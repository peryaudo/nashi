// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_iana_media_types_variant_2000(_ r: Recorder) {
    // IANA input list in docs/spec/Foundation, fetched 2026-12-14.
    r.record("registryLastUpdated", "2026-12-10")
    let inputs = [
        "font/collection",
        "image/dpx",
        "image/jp2",
        "image/png",
        "image/vnd.dxf",
        "image/vnd.sealedmedia.softseal.gif",
        "message/example",
        "message/s-http",
        "model/step",
        "model/vnd.mts",
        "model/x3d+xml",
        "multipart/x-mixed-replace",
        "text/flexfec",
        "text/prs.lines.tag",
        "text/spdx",
        "text/vnd.esmertec.theme-descriptor",
        "text/vnd.IPTC.NewsML",
        "text/vnd.wap.si",
        "video/DV",
        "video/jpeg2000",
        "video/parityfec",
        "video/vnd.dece.hd",
        "video/vnd.iptvforum.ttsmpeg2",
        "video/vnd.youtube.yt",
    ]
    let url = URL(string: "https://example.com/payload")!
    for type in inputs {
        let response = URLResponse(url: url, mimeType: type, expectedContentLength: -1, textEncodingName: nil)
        r.record(type, response.suggestedFilename)
    }
}
