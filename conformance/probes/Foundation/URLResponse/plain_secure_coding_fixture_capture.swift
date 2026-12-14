// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_secure_coding_fixture_capture(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/archive")!
    let response = URLResponse(url: url, mimeType: "application/json",
                               expectedContentLength: 4_294_967_299, textEncodingName: "utf-8")
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.outputFormat = .xml
    archiver.encode(response, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()

    // Each host records whether its own archive can be read. Capture the simulator bytes
    // separately so a later probe can use the same immutable input on both hosts.
    r.record("archive", archiver.encodedData.base64EncodedString())
}
