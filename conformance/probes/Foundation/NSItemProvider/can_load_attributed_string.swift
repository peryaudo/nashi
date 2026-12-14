// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_can_load_attributed_string(_ r: Recorder) {
    let p = NSItemProvider(object: NSAttributedString(string: "hello"))
    let classes: [any NSItemProviderReading.Type] = [NSString.self, NSAttributedString.self, NSURL.self, NSUserActivity.self]
    r.record("classes", classes.map { p.canLoadObject(ofClass: $0) })
    r.record("bridged", [p.canLoadObject(ofClass: String.self), p.canLoadObject(ofClass: URL.self)])
}
