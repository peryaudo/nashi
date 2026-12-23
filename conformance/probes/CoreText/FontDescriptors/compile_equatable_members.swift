// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_compile_equatable_members(_ r: Recorder) {
    let _: (CTFontDescriptor, CTFontDescriptor) -> Bool = { $0 == $1 }
    let _: (CFSet, CFSet) -> Bool = { $0 == $1 }
    let _: (CFCharacterSet, CFCharacterSet) -> Bool = { $0 == $1 }
    let _: (CTFontDescriptor, inout Hasher) -> Void = { $0.hash(into: &$1) }
    let _: (CFSet, inout Hasher) -> Void = { $0.hash(into: &$1) }
    let _: (CFCharacterSet, inout Hasher) -> Void = { $0.hash(into: &$1) }
    let _: (CTFontDescriptor) -> Int = { $0.hashValue }
    let _: (CFSet) -> Int = { $0.hashValue }
    let _: (CFCharacterSet) -> Int = { $0.hashValue }
    r.record("compiled", true)
}
