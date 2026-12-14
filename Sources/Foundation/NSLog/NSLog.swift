// SPDX-License-Identifier: Apache-2.0
// The area Foundation/NSLog (docs/spec/Foundation/NSLog.md).
// https://developer.apple.com/documentation/foundation/nslog(_:_:)
// https://developer.apple.com/documentation/foundation/nslogv(_:_:)

import FoundationEssentials
import Glibc
import ObjectiveC

public func NSLog(_ format: String, _ args: any CVarArg...) {
    withVaList(args) { NSLogv(format, $0) }
}

public func NSLogv(_ format: String, _ args: CVaListPointer) {
    let timestamp = Date()
    var kinds: [Int: String.FormatArgument] = [:]
    var objectPositions: [Int] = []
    _ = String.filled(format, wordAt: { position, kind in
        kinds[position] = kind
        if kind == .object {
            objectPositions.append(position)
        }
        return nil
    }, describeObject: describeLogObject)

    var words: [Int] = []
    if let last = kinds.keys.max() {
        var reader = VariadicArguments(args)
        for position in 0...last {
            words.append(reader.next(floating: kinds[position] == .floating))
        }
    }

    // The description pass visits all object occurrences before the pass that supplies the text.
    for position in objectPositions {
        _ = describeLogObject(words[position])
    }
    let message = String.filled(format, wordAt: { position, _ in words[position] },
                                describeObject: describeLogObject)
    guard !message.isEmpty else { return }

    let processName = ProcessInfo.processInfo.processName
    let prefix = "\(logTimestamp(timestamp)) \(processName)[\(getpid()):\(pthread_self())] "
    let line = prefix + message + (message.utf8.last == 10 ? "" : "\n")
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

// The process's local zone supplies the date and time fields (U11).
private func logTimestamp(_ date: Date) -> String {
    let interval = date.timeIntervalSince1970
    let wholeSeconds = interval.rounded(.down)
    var seconds = time_t(wholeSeconds)
    var local = tm()
    var buffer = [CChar](repeating: 0, count: 64)
    let count = withUnsafeMutablePointer(to: &local) { parts in
        guard localtime_r(&seconds, parts) != nil else { return 0 }
        return strftime(&buffer, buffer.count, "%Y-%m-%d %H:%M:%S", parts)
    }
    precondition(count > 0, "NSLog timestamp is outside the supported date range")
    let milliseconds = Int((interval - wholeSeconds) * 1_000)
    let fraction = String(milliseconds)
    let padding = String(repeating: "0", count: 3 - fraction.count)
    let dateTime = String(decoding: buffer.prefix(count).map(UInt8.init(bitPattern:)), as: UTF8.self)
    return dateTime + "." + padding + fraction
}

private let logWriteLock = NSLock()

/// Read a copy of the ABI's argument cursors.
internal struct VariadicArguments {
    private var stack: UnsafeRawPointer
    #if arch(x86_64)
    private let registers: UnsafeRawPointer
    private var general: Int
    private var floating: Int
    #elseif arch(arm64) && os(Linux)
    private let generalTop: UnsafeRawPointer?
    private let floatingTop: UnsafeRawPointer?
    private var general: Int
    private var floating: Int
    #endif

    init(_ list: CVaListPointer) {
        #if arch(x86_64)
        let pointer = unsafeBitCast(list, to: UnsafeRawPointer.self)
        general = Int(pointer.load(as: UInt32.self))
        floating = Int(pointer.load(fromByteOffset: 4, as: UInt32.self))
        stack = pointer.load(fromByteOffset: 8, as: UnsafeRawPointer.self)
        registers = pointer.load(fromByteOffset: 16, as: UnsafeRawPointer.self)
        #elseif arch(arm64) && os(Linux)
        // AAPCS64 va_list, stored inline or referenced by the Swift wrapper.
        (stack, generalTop, floatingTop, general, floating) = withUnsafeBytes(of: list) { bytes in
            let address = bytes.baseAddress!
            let cursor = bytes.count == MemoryLayout<UnsafeRawPointer>.size
                ? address.load(as: UnsafeRawPointer.self) : address
            return (
                cursor.load(as: UnsafeRawPointer.self),
                UnsafeRawPointer(bitPattern: cursor.load(fromByteOffset: 8, as: UInt.self)),
                UnsafeRawPointer(bitPattern: cursor.load(fromByteOffset: 16, as: UInt.self)),
                Int(cursor.load(fromByteOffset: 24, as: Int32.self)),
                Int(cursor.load(fromByteOffset: 28, as: Int32.self))
            )
        }
        #else
        stack = unsafeBitCast(list, to: UnsafeRawPointer.self)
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
        #elseif arch(arm64) && os(Linux)
        if isFloating, floating < 0 {
            defer { floating += 16 }
            return floatingTop!.load(fromByteOffset: floating, as: Int.self)
        }
        if !isFloating, general < 0 {
            defer { general += 8 }
            return generalTop!.load(fromByteOffset: general, as: Int.self)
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
            guard let result = object.perform(selector, with: nil) else { return "(null)" }
            return String(result.takeUnretainedValue() as! NSString)
        }
    }
    return String.description(ofObjectAt: word)
}
