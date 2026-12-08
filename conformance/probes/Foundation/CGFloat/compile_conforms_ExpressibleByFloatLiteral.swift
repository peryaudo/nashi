// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:ExpressibleByFloatLiteral, extension CGFloat : ExpressibleByFloatLiteral.
import Foundation
import ProbeKit

private func requiresExpressibleByFloatLiteral<T: ExpressibleByFloatLiteral>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_ExpressibleByFloatLiteral(_ r: Recorder) {
    r.record("compiles", requiresExpressibleByFloatLiteral(CGFloat.self))
}
