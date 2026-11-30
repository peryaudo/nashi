// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_conforms_expressiblebyintegerliteral(_ r: Recorder) {
    func require<T: ExpressibleByIntegerLiteral>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSNumber.self))
}
