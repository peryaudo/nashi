// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_symbols_bridge(_ r: Recorder) {
    let points = [36, 43, 33, 128512]
    let reference = NSCharacterSet.symbols as NSCharacterSet
    r.record("membership", points.map { reference.longCharacterIsMember(UInt32($0)) })
}
