// SPDX-License-Identifier: Apache-2.0
// N13: chain of the copy of the DISPATCH_DATA_DESTRUCTOR_MUNMAP block, and copy identity.
import Foundation
import ProbeKit

// The documented constant is a variable of block type in libdispatch, unavailable in Swift,
// so read it through its exported symbol. No cast to a Swift function type, no copy.
private func constantBlock(_ symbol: String) -> AnyObject? {
    guard let s = dlsym(dlopen(nil, RTLD_NOW), symbol) else { return nil }
    return Unmanaged<AnyObject>.fromOpaque(s.load(as: UnsafeRawPointer.self)).takeUnretainedValue()
}

private func chainNames(_ o: AnyObject) -> [String] {
    var out: [String] = []
    var c: AnyClass = type(of: o)
    out.append(NSStringFromClass(c))
    while true {
        guard let t = c as? NSObject.Type else { out.append("<not NSObject>"); break }
        guard let s = t.superclass() else { break }
        out.append(NSStringFromClass(s))
        c = s
    }
    return out
}

func probe_Foundation_BlockClasses_n13_copy_dispatch_destructor_munmap_other(_ r: Recorder) {
    let found = constantBlock("_dispatch_data_destructor_munmap")
    r.record("found", found != nil)
    guard let o = found else { return }
    let c = (o as! NSObject).copy() as AnyObject
    r.record("copyChain", chainNames(c))
    r.record("same", c === o)
}
