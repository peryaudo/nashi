// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_iana_media_types_variant_0000(_ r: Recorder) {
    // IANA input list in docs/spec/Foundation, fetched 2026-12-14.
    r.record("registryLastUpdated", "2026-12-10")
    let inputs = [
        "application/1d-interleaved-parityfec",
        "application/aif+json",
        "application/alto-updatestreamcontrol+json",
        "application/atsc-held+xml",
        "application/cbor",
        "application/cfw",
        "application/cnrp+xml",
        "application/cose-key-set",
        "application/DCD",
        "application/dvcs",
        "application/EmergencyCallData.Control+xml",
        "application/expect-ct-report+json",
        "application/geofeed+csv",
        "application/hyperstudio",
        "application/java-archive",
        "application/jwt",
        "application/macwriteii",
        "application/mbms-register+xml",
        "application/mmt-usd+xml",
        "application/multipart-core",
        "application/odm+xml",
        "application/pgp-encrypted",
        "application/poc-settings+xml",
        "application/prs.hpub+zip",
    ]
    let url = URL(string: "https://example.com/payload")!
    for type in inputs {
        let response = URLResponse(url: url, mimeType: type, expectedContentLength: -1, textEncodingName: nil)
        r.record(type, response.suggestedFilename)
    }
}
