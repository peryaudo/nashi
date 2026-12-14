// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_search_non_bmp_4(_ r: Recorder) {
    let string = "z\u{10400}"
    let set = CharacterSet(charactersIn: "\u{10400}")
    let stringRange = string.rangeOfCharacter(from: set).map { NSRange($0, in: string) }
    let reference = string as NSString
    let referenceRange = reference.rangeOfCharacter(from: set)
    let optionsRange = reference.rangeOfCharacter(from: set, options: .backwards)
    let bounded = reference.rangeOfCharacter(from: set, options: [], range: NSRange(location: 1, length: 2))
    r.record("string", stringRange.map { [$0.location, $0.length] })
    r.record("reference", referenceRange.location == NSNotFound ? nil : [referenceRange.location, referenceRange.length])
    r.record("backwards", optionsRange.location == NSNotFound ? nil : [optionsRange.location, optionsRange.length])
    r.record("bounded", bounded.location == NSNotFound ? nil : [bounded.location, bounded.length])
}
