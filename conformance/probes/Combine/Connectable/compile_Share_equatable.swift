// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Share is Equatable and has == taking two shares of one upstream type.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_Share_equatable(_ r: Recorder) {
    func equatable<T: Equatable>(_: T.Type) {}
    equatable(Publishers.Share<Just<Int>>.self)
    let equal: (Publishers.Share<Just<Int>>, Publishers.Share<Just<Int>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
