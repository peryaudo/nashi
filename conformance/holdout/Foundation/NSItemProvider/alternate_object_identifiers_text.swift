// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_alternate_object_identifiers_text(_ r: Recorder) {
    let p = NSItemProvider(object: "seaside" as NSString)
    r.record("identifiers", p.registeredTypeIdentifiers)
}
