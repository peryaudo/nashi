// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_alternate_file_option_identifiers(_ r: Recorder) {
    let p = NSItemProvider()
    p.registerDataRepresentation(forTypeIdentifier: "com.sample.a", visibility: .all) { done in
        done(Data([1]), nil)
        return nil
    }
    p.registerFileRepresentation(forTypeIdentifier: "com.sample.b", fileOptions: .openInPlace, visibility: .all) { _ in nil }
    p.registerFileRepresentation(forTypeIdentifier: "com.sample.a.file", fileOptions: [], visibility: .all) { _ in nil }
    r.record("all", p.registeredTypeIdentifiers(fileOptions: []))
    r.record("in_place", p.registeredTypeIdentifiers(fileOptions: .openInPlace))
}
