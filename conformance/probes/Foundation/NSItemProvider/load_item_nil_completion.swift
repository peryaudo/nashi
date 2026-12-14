// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_load_item_nil_completion(_ r: Recorder) {
    let p = NSItemProvider(item: "x" as NSString, typeIdentifier: "public.plain-text")
    r.record("registered_before_load", p.registeredTypeIdentifiers)
    p.loadItem(forTypeIdentifier: "public.plain-text", options: nil) { _, _ in }
    ProbeRunLoop.turn(2)
    r.record("returned", true)
}
