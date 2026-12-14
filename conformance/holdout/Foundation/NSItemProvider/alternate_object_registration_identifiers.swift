// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_alternate_object_registration_identifiers(_ r: Recorder) {
    let p = NSItemProvider()
    p.registerObject(NSURL(string: "https://example.com/a")!, visibility: .ownProcess)
    r.record("identifiers", p.registeredTypeIdentifiers)
}
