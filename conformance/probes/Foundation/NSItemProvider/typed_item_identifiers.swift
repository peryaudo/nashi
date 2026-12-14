// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_typed_item_identifiers(_ r: Recorder) {
    let p = NSItemProvider(item: "x" as NSString, typeIdentifier: "public.plain-text")
    r.record("identifiers", p.registeredTypeIdentifiers)
}
