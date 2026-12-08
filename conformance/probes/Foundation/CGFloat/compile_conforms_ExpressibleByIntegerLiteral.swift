// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:ExpressibleByIntegerLiteral, extension CGFloat : ExpressibleByIntegerLiteral.
import Foundation
import ProbeKit

private func requiresExpressibleByIntegerLiteral<T: ExpressibleByIntegerLiteral>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_ExpressibleByIntegerLiteral(_ r: Recorder) {
    r.record("compiles", requiresExpressibleByIntegerLiteral(CGFloat.self))
}
