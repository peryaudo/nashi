// SPDX-License-Identifier: Apache-2.0
// K3: the members deprecated in iOS 12.0 build against the oracle's SDK (referenced, not called).
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_k3_deprecated_ios12(_ r: Recorder) {
    let a: () -> NSKeyedArchiver = NSKeyedArchiver.init
    let b: (NSMutableData) -> NSKeyedArchiver = NSKeyedArchiver.init(forWritingWith:)
    let c: (Any) -> Data = NSKeyedArchiver.archivedData(withRootObject:)
    let d: (Any, String) -> Bool = NSKeyedArchiver.archiveRootObject(_:toFile:)
    let e: () -> NSKeyedUnarchiver = NSKeyedUnarchiver.init
    let f: (Data) -> NSKeyedUnarchiver = NSKeyedUnarchiver.init(forReadingWith:)
    let g: (Data) throws -> Any? = NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(_:)
    let h: (Data) -> Any? = NSKeyedUnarchiver.unarchiveObject(with:)
    let i: (String) -> Any? = NSKeyedUnarchiver.unarchiveObject(withFile:)
    _ = (a, b, c, d, e, f, g, h, i)
    r.record("built", 9)
}
