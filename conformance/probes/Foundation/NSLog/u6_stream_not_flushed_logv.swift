// SPDX-License-Identifier: Apache-2.0
// U6: bytes waiting in another buffered C stream are not written out by NSLogv.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u6_stream_not_flushed_logv(_ r: Recorder) {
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
    fputs("pending", stream)
    _ = withVaList([Int32(2)]) { NSLogv("%d", $0) }
    r.record("bytes_after_log", max(0, read(ends[0], &byte, byte.count)))
    fflush(stream)
    r.record("bytes_after_flush", max(0, read(ends[0], &byte, byte.count)))
}
