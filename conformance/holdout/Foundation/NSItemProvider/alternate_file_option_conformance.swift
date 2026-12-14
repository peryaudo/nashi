// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_alternate_file_option_conformance(_ r: Recorder) {
    let p = NSItemProvider()
    p.registerDataRepresentation(forTypeIdentifier: "com.sample.a", visibility: .all) { done in
        done(Data([1]), nil)
        return nil
    }
    p.registerFileRepresentation(forTypeIdentifier: "com.sample.b", fileOptions: .openInPlace, visibility: .all) { _ in nil }
    p.registerFileRepresentation(forTypeIdentifier: "com.sample.a.file", fileOptions: [], visibility: .all) { _ in nil }
    r.record("in_place", [ "com.sample.b", "com.sample.a.file", "com.sample.a" ].map {
        p.hasRepresentationConforming(toTypeIdentifier: $0, fileOptions: .openInPlace)
    })
}
