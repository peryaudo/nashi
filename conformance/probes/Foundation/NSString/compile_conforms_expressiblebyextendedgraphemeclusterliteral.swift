// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_conforms_expressiblebyextendedgraphemeclusterliteral(_ r: Recorder) {
    func require<T: ExpressibleByExtendedGraphemeClusterLiteral>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSString.self))
}
