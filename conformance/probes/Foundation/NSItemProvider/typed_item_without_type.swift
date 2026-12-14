// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_typed_item_without_type(_ r: Recorder) {
    let p = NSItemProvider(item: "x" as NSString, typeIdentifier: nil)
    r.record("identifiers", p.registeredTypeIdentifiers)
}
