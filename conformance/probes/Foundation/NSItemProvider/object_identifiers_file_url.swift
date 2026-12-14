// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_object_identifiers_file_url(_ r: Recorder) {
    let value = NSURL(fileURLWithPath: FileManager.default.temporaryDirectory.appendingPathComponent("a.txt").path)
    r.record("identifiers", NSItemProvider(object: value).registeredTypeIdentifiers)
}
