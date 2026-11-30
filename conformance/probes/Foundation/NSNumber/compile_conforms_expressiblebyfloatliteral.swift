// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_conforms_expressiblebyfloatliteral(_ r: Recorder) {
    func require<T: ExpressibleByFloatLiteral>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSNumber.self))
}
