// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSURL:NSCoding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_compile_NSURL_conforms_nscoding(_ r: Recorder) {
    func require<T: NSCoding>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSURL.self))
}
