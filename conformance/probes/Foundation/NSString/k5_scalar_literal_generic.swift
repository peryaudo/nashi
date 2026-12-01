// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k5_scalar_literal_generic(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func make<T: ExpressibleByUnicodeScalarLiteral>(_: T.Type) -> T { T(unicodeScalarLiteral: "\u{E9}") }
    r.record("units", units(make(NSString.self)))
}
