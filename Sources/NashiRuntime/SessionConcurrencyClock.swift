// SPDX-License-Identifier: Apache-2.0
// The clocks of Swift concurrency in a session: docs/spec/NashiHost/VirtualClock.md.

#if canImport(Glibc)
import Glibc

// `ContinuousClock.now`, `SuspendingClock.now` and so `Task.sleep` and `Clock.sleep` of the pinned
// toolchain read `swift_get_time`, which libswift_Concurrency calls directly, so no function of the
// program can stand before it. It reads `clock_gettime`, its one use of that in the library, which
// the library takes through its table of imported functions: the entry there is what is replaced.

private typealias ClockGettime = @convention(c) (clockid_t, UnsafeMutablePointer<timespec>) -> CInt

private func concurrencyClockGettime(_ id: clockid_t, _ time: UnsafeMutablePointer<timespec>) -> CInt {
    guard let clock = SessionClock.shared, let now = clock.concurrencyNanoseconds(of: id) else {
        return clock_gettime(id, time)
    }
    time.pointee = timespec(tv_sec: Int(now / 1_000_000_000), tv_nsec: Int(now % 1_000_000_000))
    return 0
}

private typealias LinkMapQuery = @convention(c) (UnsafeMutableRawPointer, CInt, UnsafeMutableRawPointer) -> CInt

/// Points libswift_Concurrency's import of `clock_gettime` at the function above, by the dynamic
/// section of the loaded library (System V ABI, "Dynamic Linking").
func redirectConcurrencyClock() {
    // `dlinfo(3)` with RTLD_DI_LINKMAP (2) gives the `struct link_map` of `<link.h>`: the load
    // address first and the address of the dynamic section third.
    var map: UnsafeMutablePointer<UInt>?
    guard let library = dlopen("libswift_Concurrency.so", RTLD_LAZY),
          let query = dlsym(nil, "dlinfo"),
          unsafeBitCast(query, to: LinkMapQuery.self)(library, 2, &map) == 0, let map else {
        fatalError("SessionClock: cannot find libswift_Concurrency")
    }
    let base = map[0]
    func read<T>(_ address: UInt, as type: T.Type) -> T {
        UnsafeRawPointer(bitPattern: address)!.loadUnaligned(as: type)
    }
    var tags: [Int64: UInt] = [:]
    var address = map[2]
    while read(address, as: Int64.self) != 0 {
        tags[read(address, as: Int64.self)] = UInt(read(address + 8, as: UInt64.self))
        address += 16
    }
    // DT_PLTRELSZ, DT_STRTAB, DT_SYMTAB and DT_JMPREL; the loader may have added the base already.
    guard let size = tags[2], let strings = tags[5], let symbols = tags[6], let relocations = tags[23] else {
        fatalError("SessionClock: libswift_Concurrency has no import table")
    }
    func loaded(_ address: UInt) -> UInt { address < base ? base + address : address }
    for relocation in stride(from: loaded(relocations), to: loaded(relocations) + size, by: 24) {
        let symbol = UInt(read(relocation + 8, as: UInt64.self) >> 32)
        let name = loaded(strings) + UInt(read(loaded(symbols) + symbol * 24, as: UInt32.self))
        guard strcmp(UnsafePointer<CChar>(bitPattern: name)!, "clock_gettime") == 0 else { continue }
        let slot = base + UInt(read(relocation, as: UInt64.self))
        let page = UInt(sysconf(Int32(_SC_PAGESIZE)))
        guard mprotect(UnsafeMutableRawPointer(bitPattern: slot & ~(page - 1)), Int(page), PROT_READ | PROT_WRITE) == 0 else {
            fatalError("SessionClock: cannot write the import table of libswift_Concurrency")
        }
        let replacement: ClockGettime = concurrencyClockGettime
        UnsafeMutableRawPointer(bitPattern: slot)!.storeBytes(of: unsafeBitCast(replacement, to: UInt.self), as: UInt.self)
        return
    }
    fatalError("SessionClock: libswift_Concurrency does not import clock_gettime")
}

/// The clock is made before the program's first statement, so that no `now` is read ahead of it.
@used @section(".init_array")
private let beginSessionClock: @convention(c) () -> Void = { _ = SessionClock.shared }
#endif
