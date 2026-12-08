// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSURL:CustomDebugStringConvertible: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_compile_NSURL_conforms_customdebugstringconvertible(_ r: Recorder) {
    func require<T: CustomDebugStringConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSURL.self))
}
