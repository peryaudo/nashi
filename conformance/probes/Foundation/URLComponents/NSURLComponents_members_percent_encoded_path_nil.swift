// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_percent_encoded_path_nil(_ r: Recorder) {
    let o = NSURLComponents(string: "https://h/a")!
    o.percentEncodedPath = nil
    r.record("path", o.percentEncodedPath)
    r.record("string", o.string)
}
