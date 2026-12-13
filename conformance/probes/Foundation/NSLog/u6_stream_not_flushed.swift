// SPDX-License-Identifier: Apache-2.0
// U6: bytes waiting in another buffered C stream are not written out by NSLog.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u6_stream_not_flushed(_ r: Recorder) {
    var ends: [Int32] = [0, 0]
    guard pipe(&ends) == 0, let stream = fdopen(ends[1], "w") else {
        r.record("pipe", false)
        return
    }
    defer {
        fclose(stream)
        close(ends[0])
    }
    _ = fcntl(ends[0], F_SETFL, O_NONBLOCK)
    var byte = [UInt8](repeating: 0, count: 16)
    setvbuf(stream, nil, _IOFBF, 4096)
    fputs("x", stream)
    NSLog("y")
    r.record("bytes_after_log", max(0, read(ends[0], &byte, byte.count)))
    fflush(stream)
    r.record("bytes_after_flush", max(0, read(ends[0], &byte, byte.count)))
}
