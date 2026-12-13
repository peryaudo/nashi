// SPDX-License-Identifier: Apache-2.0
// The area Foundation/NSLog (docs/spec/Foundation/NSLog.md).
// https://developer.apple.com/documentation/foundation/nslog(_:_:)
// https://developer.apple.com/documentation/foundation/nslogv(_:_:)

import Glibc
import ObjectiveC

public func NSLog(_ format: String, _ args: any CVarArg...) {
    withVaList(args) { NSLogv(format, $0) }
}

public func NSLogv(_ format: String, _ args: CVaListPointer) {
    var kinds: [Int: Bool] = [:]
    _ = String.filled(format, wordAt: { position, floating in
        kinds[position] = floating
        return nil
    }, describeObject: describeLogObject)

    var words: [Int] = []
    if let last = kinds.keys.max() {
        var reader = LogArguments(args)
        for position in 0...last {
            words.append(reader.next(floating: kinds[position] == true))
        }
    }

    let message = String.filled(format, wordAt: { position, _ in words[position] },
                                describeObject: describeLogObject)
    guard !message.isEmpty else { return }

    let line = "\(logTimestamp) [\(getpid())] " + message + (message.utf8.last == 10 ? "" : "\n")
    let bytes = Array(line.utf8)
    logWriteLock.lock()
    defer { logWriteLock.unlock() }
    bytes.withUnsafeBytes { buffer in
        var written = 0
        while written < buffer.count {
            let count = write(STDERR_FILENO, buffer.baseAddress! + written, buffer.count - written)
            if count > 0 {
                written += count
            } else if count == 0 || errno != EINTR {
                break
            }
        }
    }
}

// Use the UTC Unix epoch until the runtime provides a virtual clock.
private let logTimestamp = "1970-01-01 00:00:00"
private let logWriteLock = NSLock()

/// The target Swift argument list has separate general and floating-point slots on x86-64,
/// and consecutive stack slots on arm64. Read a copy of the cursors.
private struct LogArguments {
    private var stack: UnsafeRawPointer
    #if arch(x86_64)
    private let registers: UnsafeRawPointer
    private var general: Int
    private var floating: Int
    #endif

    init(_ list: CVaListPointer) {
        let pointer = unsafeBitCast(list, to: UnsafeRawPointer.self)
        #if arch(x86_64)
        general = Int(pointer.load(as: UInt32.self))
        floating = Int(pointer.load(fromByteOffset: 4, as: UInt32.self))
        stack = pointer.load(fromByteOffset: 8, as: UnsafeRawPointer.self)
        registers = pointer.load(fromByteOffset: 16, as: UnsafeRawPointer.self)
        #else
        stack = pointer
        #endif
    }

    mutating func next(floating isFloating: Bool) -> Int {
        #if arch(x86_64)
        if isFloating, floating < 176 {
            defer { floating += 16 }
            return registers.load(fromByteOffset: floating, as: Int.self)
        }
        if !isFloating, general < 48 {
            defer { general += 8 }
            return registers.load(fromByteOffset: general, as: Int.self)
        }
        #endif
        defer { stack += MemoryLayout<Int>.stride }
        return stack.load(as: Int.self)
    }
}

private func describeLogObject(_ word: Int) -> String {
    if let reference = UnsafeRawPointer(bitPattern: word) {
        let object = Unmanaged<AnyObject>.fromOpaque(reference).takeUnretainedValue()
        let selector = NSSelectorFromString("descriptionWithLocale:")
        if let object = object as? NSObject, object.responds(to: selector) {
            _ = object.perform(selector, with: nil)
            guard let result = object.perform(selector, with: nil) else { return "(null)" }
            return String(result.takeUnretainedValue() as! NSString)
        }
    }
    _ = String.description(ofObjectAt: word)
    return String.description(ofObjectAt: word)
}
