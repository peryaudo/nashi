// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_load_item_nil_completion(_ r: Recorder) {
    let p = NSItemProvider(item: "x" as NSString, typeIdentifier: "public.plain-text")
    p.loadItem(forTypeIdentifier: "public.plain-text", options: nil, completionHandler: nil)
    ProbeRunLoop.turn(2)
    r.record("returned", true)
}
