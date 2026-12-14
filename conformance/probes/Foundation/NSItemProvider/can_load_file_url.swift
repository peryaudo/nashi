// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_can_load_file_url(_ r: Recorder) {
    let p = NSItemProvider(object: NSURL(fileURLWithPath: FileManager.default.temporaryDirectory.appendingPathComponent("a.txt").path))
    let classes: [any NSItemProviderReading.Type] = [NSString.self, NSAttributedString.self, NSURL.self, NSUserActivity.self]
    r.record("classes", classes.map { p.canLoadObject(ofClass: $0) })
    r.record("bridged", [p.canLoadObject(ofClass: String.self), p.canLoadObject(ofClass: URL.self)])
}
