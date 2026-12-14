// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_object_identifiers_web_url(_ r: Recorder) {
    let value = NSURL(string: "https://example.com/a")!
    r.record("identifiers", NSItemProvider(object: value).registeredTypeIdentifiers)
}
