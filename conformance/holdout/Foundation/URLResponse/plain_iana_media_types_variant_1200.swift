// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_iana_media_types_variant_1200(_ r: Recorder) {
    // IANA input list in docs/spec/Foundation, fetched 2026-12-14.
    r.record("registryLastUpdated", "2026-12-10")
    let inputs = [
        "application/vnd.mfmp",
        "application/vnd.modl",
        "application/vnd.ms-excel",
        "application/vnd.ms-powerpoint.template.macroEnabled.12",
        "application/vnd.ms-xpsdocument",
        "application/vnd.ncd.control",
        "application/vnd.noblenet-web",
        "application/vnd.nomos+json",
        "application/vnd.oasis.opendocument.formula",
        "application/vnd.oci.image.manifest.v1+json",
        "application/vnd.oma.bcast.ltkm",
        "application/vnd.oma.dd2+xml",
        "application/vnd.omads-folder+xml",
        "application/vnd.openprinttag",
        "application/vnd.openxmlformats-officedocument.presentationml.notesMaster+xml",
        "application/vnd.openxmlformats-officedocument.spreadsheetml.calcChain+xml",
        "application/vnd.openxmlformats-officedocument.spreadsheetml.table+xml",
        "application/vnd.openxmlformats-officedocument.wordprocessingml.footnotes+xml",
        "application/vnd.otps.ct-kip+xml",
        "application/vnd.picsel",
        "application/vnd.project-graph",
        "application/vnd.radisys.msml-audit-conn+xml",
        "application/vnd.recordare.musicxml",
        "application/vnd.scribus",
    ]
    let url = URL(string: "https://example.com/payload")!
    for type in inputs {
        let response = URLResponse(url: url, mimeType: type, expectedContentLength: -1, textEncodingName: nil)
        r.record(type, response.suggestedFilename)
    }
}
