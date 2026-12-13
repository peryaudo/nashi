// SPDX-License-Identifier: Apache-2.0
// N12: whether a capturing block of the named class is a malloc allocation, before any copy.
import Foundation
import ProbeKit

private func allocated(_ p: UnsafeRawPointer) -> Bool {
#if canImport(Darwin)
    return malloc_size(p) > 0
#else
    // Linux, whose module map leaves dladdr out: an address in no loaded image.
    typealias Dladdr = @convention(c) (UnsafeRawPointer, UnsafeMutablePointer<UnsafeRawPointer?>) -> Int32
    let dladdr = unsafeBitCast(dlsym(nil, "dladdr")!, to: Dladdr.self)
    var info = [UnsafeRawPointer?](repeating: nil, count: 4)
    return dladdr(p, &info) == 0
#endif
}

func probe_Foundation_BlockClasses_n12_heap_storage_capture(_ r: Recorder) {
    var n = 1
    let b: @convention(block) () -> Void = { n += 1 }
    let o = unsafeBitCast(b, to: AnyObject.self)
    r.record("name", NSStringFromClass(type(of: o)))
    withExtendedLifetime(o) {
        r.record("allocated", allocated(UnsafeRawPointer(Unmanaged.passUnretained(o).toOpaque())))
    }
    // Control: a class object is static data of a loaded image.
    let k: AnyClass = NSObject.self
    r.record("classObjectAllocated", allocated(unsafeBitCast(k, to: UnsafeRawPointer.self)))
    r.record("n", n)
}
