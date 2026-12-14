// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_instance_writable_file_url(_ r: Recorder) {
    let value: any NSItemProviderWriting = NSURL(fileURLWithPath: FileManager.default.temporaryDirectory.appendingPathComponent("a.txt").path)
    r.record("identifiers", value.writableTypeIdentifiersForItemProvider)
}
