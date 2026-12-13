// SPDX-License-Identifier: Apache-2.0
// U6: fflush of a fully buffered standard output after NSLog. The stream is left unbuffered.
import Foundation
import ProbeKit

// Swift 6 on Linux does not let code name the mutable global `stdout`, so it is looked up there.
private func standardOutput() -> UnsafeMutablePointer<FILE>? {
    #if canImport(Darwin)
    return stdout
    #else
    return dlsym(nil, "stdout")?.assumingMemoryBound(to: UnsafeMutablePointer<FILE>?.self).pointee
    #endif
}

func probe_Foundation_NSLog_u6_stdout_fflush(_ r: Recorder) {
    guard let stream = standardOutput() else {
        r.record("stream", false)
        return
    }
    fflush(stream)
    r.record("buffered", setvbuf(stream, nil, _IOFBF, 4096) == 0)
    print("x", terminator: "")
    NSLog("y")
    r.record("fflush", Int(fflush(stream)))
    setvbuf(stream, nil, _IONBF, 0)
}
