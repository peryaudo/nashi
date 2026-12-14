// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_symbols_sample(_ r: Recorder) {
    let set = NSMutableCharacterSet.symbol()
    let points: [UInt32] = [36, 43, 33, 128512]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
