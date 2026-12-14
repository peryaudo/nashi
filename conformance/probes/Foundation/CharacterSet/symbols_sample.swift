// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_symbols_sample(_ r: Recorder) {
    let points = [36, 43, 33, 128512]
    r.record("value", points.map { CharacterSet.symbols.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.symbols.contains(Unicode.Scalar($0)!) })
}
