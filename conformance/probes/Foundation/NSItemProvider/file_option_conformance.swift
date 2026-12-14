// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_file_option_conformance(_ r: Recorder) {
    let p = NSItemProvider()
    p.registerDataRepresentation(forTypeIdentifier: "com.example.a", visibility: .all) { done in
        done(Data([1]), nil)
        return nil
    }
    p.registerFileRepresentation(forTypeIdentifier: "com.example.b", fileOptions: .openInPlace, visibility: .all) { _ in nil }
    p.registerFileRepresentation(forTypeIdentifier: "com.example.a.file", fileOptions: [], visibility: .all) { _ in nil }
    r.record("in_place", [ "com.example.b", "com.example.a.file", "com.example.a" ].map {
        p.hasRepresentationConforming(toTypeIdentifier: $0, fileOptions: .openInPlace)
    })
}
