// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_can_load_data_0(_ r: Recorder) {
    let p = NSItemProvider()
    p.registerDataRepresentation(forTypeIdentifier: "public.utf8-plain-text", visibility: .all) { done in
        done(Data([1]), nil)
        return nil
    }
    let classes: [any NSItemProviderReading.Type] = [NSString.self, NSAttributedString.self, NSURL.self, NSUserActivity.self]
    r.record("classes", classes.map { p.canLoadObject(ofClass: $0) })
    r.record("bridged", [p.canLoadObject(ofClass: String.self), p.canLoadObject(ofClass: URL.self)])
}
