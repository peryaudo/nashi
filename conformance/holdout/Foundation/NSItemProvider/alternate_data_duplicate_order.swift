// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_alternate_data_duplicate_order(_ r: Recorder) {
    let p = NSItemProvider()
    p.registerDataRepresentation(forTypeIdentifier: "com.sample.a", visibility: .all) { done in
        done(Data([1]), nil)
        return nil
    }
    p.registerDataRepresentation(forTypeIdentifier: "com.sample.b", visibility: .all) { done in
        done(Data([1]), nil)
        return nil
    }
    p.registerDataRepresentation(forTypeIdentifier: "com.sample.a", visibility: .all) { done in
        done(Data([7]), nil)
        return nil
    }
    r.record("identifiers", p.registeredTypeIdentifiers)
}
