// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_iana_media_types_variant_0400(_ r: Recorder) {
    // IANA input list in docs/spec/Foundation, fetched 2026-12-14.
    r.record("registryLastUpdated", "2026-12-10")
    let inputs = [
        "application/prs.nprend",
        "application/QSIG",
        "application/rpki-publication",
        "application/scitt-statement+cose",
        "application/sensml+cbor",
        "application/sipc",
        "application/ssml+xml",
        "application/tamp-sequence-adjust-confirm",
        "application/tm+json",
        "application/ulpfec",
        "application/vnd.1ob",
        "application/vnd.3gpp.mcdata-msgstore-ctrl-request+xml",
        "application/vnd.3gpp.mcptt-user-profile+xml",
        "application/vnd.3gpp.pic-bw-var",
        "application/vnd.3gpp.seal-network-QoS-management-info+xml",
        "application/vnd.3gpp.v2x",
        "application/vnd.aether.imp",
        "application/vnd.agtp.identity+yaml",
        "application/vnd.apache.parquet",
        "application/vnd.artsquare",
        "application/vnd.BCG.TrustDeclaration",
        "application/vnd.c3voc.schedule+json",
        "application/vnd.cloanto.rp9",
        "application/vnd.collabio.xodocuments.presentation-template",
    ]
    let url = URL(string: "https://example.com/payload")!
    for type in inputs {
        let response = URLResponse(url: url, mimeType: type, expectedContentLength: -1, textEncodingName: nil)
        r.record(type, response.suggestedFilename)
    }
}
