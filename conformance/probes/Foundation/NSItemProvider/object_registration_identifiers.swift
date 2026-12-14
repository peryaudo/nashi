// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_object_registration_identifiers(_ r: Recorder) {
    let p = NSItemProvider()
    p.registerObject("registered" as NSString, visibility: .ownProcess)
    r.record("identifiers", p.registeredTypeIdentifiers)
}
