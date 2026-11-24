// SPDX-License-Identifier: Apache-2.0
import ApiUsageCore
import Foundation

// A long chain of calls is a deep tree, and the tree is walked by recursion: give the walk room.
nonisolated(unsafe) var status = Command.cannot
let finished = DispatchSemaphore(value: 0)
let worker = Thread {
    status = Command.run(
        Array(CommandLine.arguments.dropFirst()),
        output: { FileHandle.standardOutput.write(Data($0.utf8)) },
        diagnostics: { FileHandle.standardError.write(Data($0.utf8)) })
    finished.signal()
}
worker.stackSize = 1 << 30
worker.start()
finished.wait()
exit(status)
