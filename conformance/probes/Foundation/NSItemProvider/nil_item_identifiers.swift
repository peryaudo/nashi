// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_nil_item_identifiers(_ r: Recorder) {
    let p = NSItemProvider(item: nil, typeIdentifier: nil)
    r.record("identifiers", p.registeredTypeIdentifiers)
}
