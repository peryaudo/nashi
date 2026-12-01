// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k5_cluster_literal_generic(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func make<T: ExpressibleByExtendedGraphemeClusterLiteral>(_: T.Type) -> T { T(extendedGraphemeClusterLiteral: "e\u{301}") }
    r.record("units", units(make(NSString.self)))
}
