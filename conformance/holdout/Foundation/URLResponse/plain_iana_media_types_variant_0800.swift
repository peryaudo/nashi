// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_iana_media_types_variant_0800(_ r: Recorder) {
    // IANA input list in docs/spec/Foundation, fetched 2026-12-14.
    r.record("registryLastUpdated", "2026-12-10")
    let inputs = [
        "application/vnd.commonspace",
        "application/vnd.cups-postscript",
        "application/vnd.datalog",
        "application/vnd.dm.delegation+xml",
        "application/vnd.dvb.esgcontainer",
        "application/vnd.dxr",
        "application/vnd.emclient.accessrequest+xml",
        "application/vnd.etsi.asic-e+zip",
        "application/vnd.etsi.timestamp-token",
        "application/vnd.fafa+yaml",
        "application/vnd.fluxtime.clip",
        "application/vnd.fujixerox.ART4",
        "application/vnd.gentoo.ebuild",
        "application/vnd.gerber",
        "application/vnd.grafeq",
        "application/vnd.hdt",
        "application/vnd.ibm.electronic-media",
        "application/vnd.ims.lis.v2.result+json",
        "application/vnd.intu.qfx",
        "application/vnd.jam",
        "application/vnd.kde.karbon",
        "application/vnd.krypteon.krpt",
        "application/vnd.lotus-screencam",
        "application/vnd.mcd",
    ]
    let url = URL(string: "https://example.com/payload")!
    for type in inputs {
        let response = URLResponse(url: url, mimeType: type, expectedContentLength: -1, textEncodingName: nil)
        r.record(type, response.suggestedFilename)
    }
}
