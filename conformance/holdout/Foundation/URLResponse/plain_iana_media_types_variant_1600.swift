// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_iana_media_types_variant_1600(_ r: Recorder) {
    // IANA input list in docs/spec/Foundation, fetched 2026-12-14.
    r.record("registryLastUpdated", "2026-12-10")
    let inputs = [
        "application/vnd.sealed.xls",
        "application/vnd.sigrok.session",
        "application/vnd.sri",
        "application/vnd.syncml.dm.notification",
        "application/vnd.tri.onesource",
        "application/vnd.uplanet.bearer-choice",
        "application/vnd.veraison.nvidia-gpu-evidence+json",
        "application/vnd.wantverse",
        "application/vnd.wolfram.mathematica.package",
        "application/vnd.xmi+xml",
        "application/vnd.yellowriver-custom-menu",
        "application/webpush-options+json",
        "application/xcap-diff+xml",
        "application/xv+xml",
        "audio/aac",
        "audio/dsr-es201108",
        "audio/EVRCNW1",
        "audio/G726-40",
        "audio/MELP",
        "audio/PCMA-WB",
        "audio/sofa",
        "audio/vnd.4SB",
        "audio/vnd.dolby.pl2z",
        "audio/vnd.opennbs.nbs",
    ]
    let url = URL(string: "https://example.com/payload")!
    for type in inputs {
        let response = URLResponse(url: url, mimeType: type, expectedContentLength: -1, textEncodingName: nil)
        r.record(type, response.suggestedFilename)
    }
}
