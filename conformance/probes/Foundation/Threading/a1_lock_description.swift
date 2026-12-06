// SPDX-License-Identifier: Apache-2.0
// A1: description of a new NSLock, NSRecursiveLock and NSCondition, without a name and with the
// name "probe.lock", addresses masked; and whether debugDescription equals description.
// Every 0x and the hexadecimal digits after it are replaced by 0x<addr>.
import Foundation
import ProbeKit

private func mask(_ s: String) -> String {
    let chars = Array(s)
    var out = ""
    var i = 0
    while i < chars.count {
        if chars[i] == "0", i + 1 < chars.count, chars[i + 1] == "x" {
            out += "0x<addr>"
            i += 2
            while i < chars.count, chars[i].isHexDigit { i += 1 }
        } else {
            out.append(chars[i])
            i += 1
        }
    }
    return out
}

func probe_Foundation_Threading_a1_lock_description(_ r: Recorder) {
    let lock = NSLock()
    let recursive = NSRecursiveLock()
    let condition = NSCondition()
    var texts: [[String]] = []
    var debugEqual: [[Bool]] = []
    for object in [lock, recursive, condition] as [NSObject] {
        texts.append([mask(object.description)])
        debugEqual.append([object.debugDescription == object.description])
    }
    lock.name = "probe.lock"
    recursive.name = "probe.lock"
    condition.name = "probe.lock"
    for (index, object) in ([lock, recursive, condition] as [NSObject]).enumerated() {
        texts[index].append(mask(object.description))
        debugEqual[index].append(object.debugDescription == object.description)
    }
    for (index, label) in ["NSLock", "NSRecursiveLock", "NSCondition"].enumerated() {
        r.record(label, texts[index])
        r.record(label + "_debug_equals_description", debugEqual[index])
    }
}
