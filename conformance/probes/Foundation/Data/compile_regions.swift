// SPDX-License-Identifier: Apache-2.0
// Compile probe: regions, the requirement of DataProtocol, is a collection of contiguous byte regions.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_regions(_ r: Recorder) {
    func count<T: BidirectionalCollection>(_ c: T) -> Int where T.Element: ContiguousBytes & DataProtocol { c.count }
    let f: (Data) -> Data.Regions = { $0.regions }
    let g: (Data) -> Int = { count($0.regions) }
    _ = (f, g)
    r.record("compiles", true)
}
