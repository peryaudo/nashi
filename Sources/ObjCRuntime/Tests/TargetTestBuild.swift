// SPDX-License-Identifier: Apache-2.0

// FoundationBridgeTests and UIKitTests link this source into their separate test targets.

import Foundation

let hungBuildSeconds = 3600

/// The normal build writes flags with absolute paths, so keep those outputs in place.
enum TargetTestBuild {
    static func existing(_ module: String, in repository: URL) throws -> URL? {
        let output = repository.appendingPathComponent(".build/nashi-target/\(module)")
        let attributes: [FileAttributeKey: Any]
        do {
            attributes = try FileManager.default.attributesOfItem(atPath: output.path)
        } catch let error as CocoaError where error.code == .fileNoSuchFile || error.code == .fileReadNoSuchFile {
            return nil
        }
        guard attributes[.type] as? FileAttributeType == .typeDirectory else {
            throw TestFailure(description: "expected a build output directory at \(output.path)")
        }
        let flags = output.appendingPathComponent("flags.json")
        let metadata = try FileManager.default.attributesOfItem(atPath: flags.path)
        guard metadata[.type] as? FileAttributeType == .typeRegular else {
            throw TestFailure(description: "expected a regular flags file at \(flags.path)")
        }
        return output
    }

    static func frameworks(in repository: URL, scratch: URL) throws -> URL {
        if let output = try existing("frameworks", in: repository) { return output }
        let output = scratch.appendingPathComponent("frameworks")
        let tool = repository.appendingPathComponent("Sources/ObjCRuntime/build-frameworks")
        try build([tool.path, "--out", output.path])
        return output
    }

    static func build(_ command: [String]) throws {
        let ended = try execute(command + ["--timeout", String(hungBuildSeconds)])
        guard ended.silentSuccess else {
            throw TestFailure(description: "\(command.joined(separator: " ")) ended with status \(ended.status) and said:\n\(ended.everything)")
        }
    }
}

/// The acceptance runner applies its own limit to each compiler and program invocation.
func executeAcceptance(_ command: [String]) throws -> Ended {
    let limit = String(hungBuildSeconds)
    return try execute(command + ["--timeout", limit, "--build-timeout", limit], seconds: 86_400)
}

struct Ended {
    var status: Int32
    var signalled: Bool
    var output: String
    var errors: String

    var everything: String { output + errors }
    /// Ended with status 0 and without a word.
    var silentSuccess: Bool { status == 0 && !signalled && everything.isEmpty }
}

struct TestFailure: Error, CustomStringConvertible {
    var description: String
}

/// Runs a command to its end. If it reaches the hang limit, kill it and report the limit.
func execute(_ command: [String], in directory: URL? = nil, seconds: Int = hungBuildSeconds) throws -> Ended {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: command[0])
    process.arguments = Array(command.dropFirst())
    process.currentDirectoryURL = directory
    process.standardInput = FileHandle.nullDevice
    let pipes = [Pipe(), Pipe()]
    process.standardOutput = pipes[0]
    process.standardError = pipes[1]
    let read = Read()
    let readers = DispatchGroup()
    for (index, pipe) in pipes.enumerated() {
        readers.enter()
        DispatchQueue.global().async {
            read.set(index, pipe.fileHandleForReading.readDataToEndOfFile())
            readers.leave()
        }
    }
    let terminated = DispatchSemaphore(value: 0)
    process.terminationHandler = { _ in terminated.signal() }
    do {
        try process.run()
    } catch {
        for pipe in pipes { try? pipe.fileHandleForWriting.close() }
        readers.wait()
        throw error
    }
    if terminated.wait(timeout: .now() + .seconds(seconds)) == .timedOut, process.isRunning {
        kill(process.processIdentifier, SIGKILL)
        process.waitUntilExit()
        throw TestFailure(description: "command reached its \(seconds)-second hang limit: \(command.joined(separator: " "))")
    }
    process.waitUntilExit()
    readers.wait()
    return Ended(status: process.terminationStatus, signalled: process.terminationReason == .uncaughtSignal,
                 output: String(decoding: read.get(0), as: UTF8.self), errors: String(decoding: read.get(1), as: UTF8.self))
}

/// What the two readers of `execute` read, each on a thread of its own.
private final class Read: @unchecked Sendable {
    private let lock = NSLock()
    private var data = [Data(), Data()]

    func set(_ index: Int, _ value: Data) {
        lock.lock()
        data[index] = value
        lock.unlock()
    }

    func get(_ index: Int) -> Data {
        lock.lock()
        defer { lock.unlock() }
        return data[index]
    }
}
